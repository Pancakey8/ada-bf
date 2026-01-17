with Brainfuck;

package body Brainfuck
  with SPARK_Mode
is
   procedure Parse_BF
     (Input     : String;
      Prog      : out Program;
      Prog_Size : out Natural;
      Success   : out Boolean)
   is
      -- +1 upper bound for the last iteration
      subtype Program_Index is Positive range 1 .. Input'Length + 1;
      Prog_Next : Program_Index := 1;

      type Loop_Array is array (Positive range <>) of Program_Index;
      Stack      : Loop_Array (Program_Index) := [others => 1];
      Stack_Next : Program_Index := 1;

      use BF_Types;
   begin
      Prog := [others => Instruction'(Kind => Increment)];
      for I in Input'Range loop
         pragma Loop_Invariant (Prog_Next <= Input'Length);
         pragma Loop_Invariant (Stack_Next <= Input'Length);
         pragma Loop_Invariant (Prog_Next - 1 <= I - Input'First);
         pragma Loop_Invariant (Prog_Next >= Prog_Next'Loop_Entry);
         pragma Loop_Invariant (Stack_Next - 1 <= I - Input'First);
         case Input (I) is
            when '+'    =>
               Prog (Prog_Next) := Instruction'(Kind => Increment);
               Prog_Next := Prog_Next + 1;

            when '-'    =>
               Prog (Prog_Next) := Instruction'(Kind => Decrement);
               Prog_Next := Prog_Next + 1;

            when '>'    =>
               Prog (Prog_Next) := Instruction'(Kind => ShiftRight);
               Prog_Next := Prog_Next + 1;

            when '<'    =>
               Prog (Prog_Next) := Instruction'(Kind => ShiftLeft);
               Prog_Next := Prog_Next + 1;

            when '['    =>
               -- TODO: This won't create forward jumps. Prove that.
               -- 1) If string ends with '[', then the value we push here is
               -- exactly the Prog_Next after the loop. This is out of bounds,
               -- however, we raise `Parse_Fail` for the lingering value.
               -- 2) If the input is proper (i.e. no `Parse_Fail`), then any
               -- value in Stack is either 1 (unassigned/default) or equal to an
               -- old value of Prog_Next. Since Prog_Next never decreases, it is
               -- >Stack (I) for all I.
               Stack (Stack_Next) := Prog_Next;
               Stack_Next := Stack_Next + 1;

            when ']'    =>
               if Stack_Next = 1 then
                  Success := False;
                  Prog_Size := 0;
                  return;
               else
                  Stack_Next := Stack_Next - 1;
                  Prog (Prog_Next) := Instruction'(Jump, Stack (Stack_Next));
                  Prog_Next := Prog_Next + 1;
               end if;

            when others =>
               Success := False;
               Prog_Size := 0;
               return;
         end case;
      end loop;
      if Stack_Next /= 1 then
         Success := False;
         Prog_Size := 0;
         return;
      end if;
      Prog_Size := Prog_Next - 1;
      Success := True;
   end Parse_BF;
end Brainfuck;
