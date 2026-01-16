with Brainfuck;

package Optimizer
  with SPARK_Mode
is
   type Effect (Width : Positive) is record
      Cell_Effect  : Brainfuck.Cell_Array (1 .. Width);
      Cursor_Start : Positive;
      Cursor_End   : Positive;
   end record
   with
     Predicate =>
       Cursor_Start in Cell_Effect'Range
       and then Cursor_End in Cell_Effect'Range;

   subtype Pure_Character is Character
   with Static_Predicate => Pure_Character in '>' | '<' | '+' | '-';

   type Pure_String is array (Positive range <>) of Pure_Character;

   -- Compute the effect of a pure operation consisting of `>`, `<`, `+`, `-`
   function Effect_Of (Pure : Pure_String) return Effect
   with Pre => Pure'Length /= 0 and then Pure'Length < Integer'Last / 2 - 1;
end Optimizer;
