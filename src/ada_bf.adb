with Ada.Text_IO;
with Brainfuck;
with Optimizer;

procedure Ada_Bf is
   Input : constant String := "+++++[-]";
   P     : Brainfuck.Program (1 .. Input'Size);
   S     : Natural;
begin
   Brainfuck.Parse_BF ("[+++++[-]]", P, S);
   if S > 0 then
      Ada.Text_IO.Put_Line (P (1 .. S)'Image);
   end if;
end Ada_Bf;
