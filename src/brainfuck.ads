with Optimizer;
with BF_Types;
with Unchecked_Deallocation;

package Brainfuck
  with SPARK_Mode
is
   use BF_Types;

   procedure Parse_BF
     (Input     : String;
      Prog      : out Program;
      Prog_Size : out Natural;
      Success   : out Boolean)
   with
     Pre =>
       Prog'Length >= Input'Length -- Covers worst case
       and then Input'Length > 0
       and then Input'Length /= Positive'Last
       and then Prog'First = 1;

   type Effect_Access is access Optimizer.Effect;

   procedure Effect_Free is new
     Unchecked_Deallocation
       (Object => Optimizer.Effect,
        Name   => Effect_Access);

   type Optimized_Operation_Kind is (Plain, Compressed);
   type Optimized_Operation (Kind : Optimized_Operation_Kind := Plain) is
   record
      case Kind is
         when Plain =>
            Instr : Instruction;

         when Compressed =>
            Eff : Effect_Access;
      end case;
   end record;

   type Optimized_Program is array (Positive range <>) of Optimized_Operation;
end Brainfuck;
