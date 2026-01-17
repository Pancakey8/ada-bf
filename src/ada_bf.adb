with Ada.Text_IO;
with Brainfuck;
with BF_Types;
with Optimizer;

procedure Ada_Bf is
   Input   : constant String := "+++++";
   P       : BF_Types.Program (1 .. Input'Length);
   S       : Natural;
   Success : Boolean;
begin
   Brainfuck.Parse_BF (Input, P, S, Success);
   if Success and then S > 0 then
      Ada.Text_IO.Put_Line (P (1 .. S)'Image);
   end if;
   declare
      Eff : constant Optimizer.Effect := Optimizer.Effect_Of (P (1 .. S));
   begin
      Ada.Text_IO.Put_Line (Eff'Image);
   end;
end Ada_Bf;
