with Brainfuck;

package body Brainfuck
  with SPARK_Mode
is
   procedure Parse_BF
     (Input : String; Prog : out Program; Prog_Size : out Natural)
   is
      -- +1 upper bound for the last iteration
      subtype Program_Index is Positive range 1 .. Input'Length + 1;
      Prog_Next : Program_Index := 1;
      Prog_Prev : Program_Index := 1
      with Ghost;

      type Loop_Array is array (Positive range <>) of Program_Index;
      Stack      : Loop_Array (Program_Index) := [others => 1];
      Stack_Next : Program_Index := 1;
   begin
      Prog := [others => Instruction'(Kind => Increment)];
      for I in Input'Range loop
         pragma Loop_Invariant (Prog_Next <= Input'Length);
         pragma Loop_Invariant (Stack_Next <= Input'Length);
         pragma Loop_Invariant (Prog_Next - 1 <= I - Input'First);
         pragma Loop_Invariant (Prog_Next >= Prog_Next'Loop_Entry);
         pragma Loop_Invariant (Stack_Next - 1 <= I - Input'First);
         pragma Loop_Invariant (Prog_Next >= Prog_Prev);
         pragma
           Loop_Invariant
             (Stack_Next = 1
                or else (for all J in 1 .. Stack_Next - 1 =>
                           Stack (J) <= Prog_Prev));
         Prog_Prev := Prog_Next;
         case Input (I) is
            when '+'    =>
               Prog (Prog_Next) := Brainfuck.Instruction'(Kind => Increment);
               Prog_Next := Prog_Next + 1;

            when '-'    =>
               Prog (Prog_Next) := Brainfuck.Instruction'(Kind => Decrement);
               Prog_Next := Prog_Next + 1;

            when '>'    =>
               Prog (Prog_Next) := Brainfuck.Instruction'(Kind => ShiftRight);
               Prog_Next := Prog_Next + 1;

            when '<'    =>
               Prog (Prog_Next) := Brainfuck.Instruction'(Kind => ShiftLeft);
               Prog_Next := Prog_Next + 1;

            when '['    =>
               Stack (Stack_Next) := Prog_Next;
               Stack_Next := Stack_Next + 1;

            when ']'    =>
               if Stack_Next = 1 then
                  raise Parse_Fail;
               else
                  Stack_Next := Stack_Next - 1;
                  Prog (Prog_Next) :=
                    Brainfuck.Instruction'(Jump, Stack (Stack_Next));
                  Prog_Next := Prog_Next + 1;
               end if;

            when others =>
               raise Parse_Fail;
         end case;
      end loop;
      if Stack_Next /= 1 then
         raise Parse_Fail;
      end if;
      Prog_Size := Prog_Next - 1;
   end Parse_BF;
end Brainfuck;
