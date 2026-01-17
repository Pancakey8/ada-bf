package Brainfuck
  with SPARK_Mode
is
   subtype Cell is Integer;
   type Cell_Array is array (Positive range <>) of Cell;

   type Instruction_Kind is
     (Increment, Decrement, ShiftLeft, ShiftRight, Print, Read, Jump);
   type Instruction (Kind : Instruction_Kind := Increment) is record
      case Kind is
         when Jump =>
            Where : Positive;

         when others =>
            null;
      end case;
   end record;

   type Program is array (Positive range <>) of Instruction;

   Parse_Fail : exception;

   procedure Parse_BF
     (Input : String; Prog : out Program; Prog_Size : out Natural)
   with
     Pre               =>
       Prog'Length >= Input'Length
       and then Input'Length > 0
       and then Input'Length /= Positive'Last
       and then Prog'First = 1, -- Covers worst case
     Exceptional_Cases => (Parse_Fail => True);
end Brainfuck;
