with BF_Types;

package Optimizer
  with SPARK_Mode
is
   use BF_Types;

   type Effect (Width : Positive) is record
      Cell_Effect  : Cell_Array (1 .. Width);
      Cursor_Start : Positive;
      Cursor_End   : Positive;
   end record
   with
     Predicate =>
       Cursor_Start in Cell_Effect'Range
       and then Cursor_End in Cell_Effect'Range;

   function Is_Pure (I : Instruction) return Boolean
   with Ghost;
   pragma Annotate (GNATprove, Inline_For_Proof, Is_Pure);

   function Is_Pure (I : Instruction) return Boolean
   is (I.Kind in ShiftLeft | ShiftRight | Increment | Decrement);

   -- Compute the effect of a pure operation consisting of `>`, `<`, `+`, `-`
   function Effect_Of (Pure : Program) return Effect
   with
     Pre =>
       Pure'Length /= 0
       and then Pure'Length < Integer'Last / 2 - 1
       and then (for all I of Pure => Is_Pure (I));
end Optimizer;
