package Brainfuck
  with SPARK_Mode
is
   subtype Cell is Integer;
   Cell_Count : constant Positive := 30_000;
   type Cell_Array is array (Positive range <>) of Cell;
end Brainfuck;
