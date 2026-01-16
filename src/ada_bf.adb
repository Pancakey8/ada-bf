with Ada.Text_IO;
with Brainfuck;
with Optimizer;

procedure Ada_Bf is
   E1 : constant Optimizer.Effect := Optimizer.Effect_Of (">+>+");
   E2 : constant Optimizer.Effect := Optimizer.Effect_Of ("<<<++>--");
   E3 : constant Optimizer.Effect := Optimizer.Effect_Of ("++-+++");
begin
   Ada.Text_IO.Put_Line (E1'Image);
   Ada.Text_IO.Put_Line (E2'Image);
   Ada.Text_IO.Put_Line (E3'Image);
end Ada_Bf;
