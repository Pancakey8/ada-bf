package BF_Types is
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
end BF_Types;
