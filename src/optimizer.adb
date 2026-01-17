package body Optimizer
  with SPARK_Mode
is
   function Effect_Of (Pure : Program) return Effect is
      Cursor      : Integer := 0;
      Left, Right : Integer := 0;
      use type BF_Types.Cell;
   begin
      for I in Pure'Range loop
         pragma Loop_Invariant (Right >= Right'Loop_Entry);
         pragma Loop_Invariant (Cursor <= Right);
         pragma Loop_Invariant (Left <= Left'Loop_Entry);
         pragma Loop_Invariant (Cursor >= Left);
         pragma Loop_Invariant (Cursor <= I - Pure'First);
         pragma Loop_Invariant (Cursor >= -(I - Pure'First));
         -- (1)
         pragma Loop_Invariant (Right <= (I - Pure'First + 1));
         pragma Loop_Invariant (Left >= -(I - Pure'First + 1));
         case Pure (I).Kind is
            when BF_Types.ShiftRight =>
               Cursor := Cursor + 1;
               if Cursor > Right then
                  Right := Cursor;
               end if;

            when BF_Types.ShiftLeft  =>
               Cursor := Cursor - 1;
               if Cursor < Left then
                  Left := Cursor;
               end if;

            when BF_Types.Increment  =>
               null;

            when BF_Types.Decrement  =>
               null;

            when others              =>
               pragma Assert (False);
         end case;
      end loop;

      -- (1): I in 1..Pure'Range, so we have upper/lower bounds here.
      pragma Assert (Right <= (Pure'Last - Pure'First + 1));
      pragma Assert (Left >= -(Pure'Last - Pure'First + 1));

      declare
         Cursor_Start  : constant Positive := -Left + 1;
         Cursor_End    : constant Positive := Cursor - Left + 1;
         Width         : constant Positive := Right - Left + 1;
         Cell_Effect   : BF_Types.Cell_Array (1 .. Width) := [others => 0];
         Effect_Cursor : Positive := Cursor_Start;
      begin
         for I in Pure'Range loop
            pragma
              Loop_Invariant
                (for all C of Cell_Effect => C <= I - Pure'First + 1);
            pragma
              Loop_Invariant
                (for all C of Cell_Effect => C >= -(I - Pure'First + 1));
            -- Based on the previous loop, Cursor ∈ [Left, Right].
            pragma Assert (Cursor in Left .. Right);
            -- Effect_Cursor = Cursor - Left + 1 based on our transformation.
            -- Left <= Cursor <= Right
            -- 0 <= Cursor - Left <= Right - Left
            -- 1 <= Cursor - Left + 1 <= Right - Left + 1
            -- 1 <= Effect_Cursor <= Width
            -- Thus, we may assume:
            pragma Assume (Effect_Cursor in 1 .. Width);
            case Pure (I).Kind is
               when BF_Types.ShiftRight =>
                  Effect_Cursor := Effect_Cursor + 1;

               when BF_Types.ShiftLeft  =>
                  pragma Assume (Effect_Cursor > 1);
                  Effect_Cursor := Effect_Cursor - 1;

               when BF_Types.Increment  =>
                  Cell_Effect (Effect_Cursor) :=
                    Cell_Effect (Effect_Cursor) + 1;

               when BF_Types.Decrement  =>
                  Cell_Effect (Effect_Cursor) :=
                    Cell_Effect (Effect_Cursor) - 1;

               when others              =>
                  pragma Assert (False);
            end case;
         end loop;
         return
           Effect'
             (Width        => Width,
              Cursor_Start => Cursor_Start,
              Cursor_End   => Cursor_End,
              Cell_Effect  => Cell_Effect);
      end;
   end Effect_Of;
end Optimizer;
