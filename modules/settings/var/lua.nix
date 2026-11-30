{ lib, ... }: {
  options.lua.cycleWorkspace = lib.mkOption {
    type = lib.types.functionTo lib.types.raw;
    description = "Lua function that focuses the next (1) or previous (-1) populated numbered workspace.";
  };

  config.lua.cycleWorkspace = dir: lib.generators.mkLuaInline ''
    function()
      local cur = hl.get_active_workspace()
      local ids = {}
      for _, ws in ipairs(hl.get_workspaces()) do
        local id = ws.id
        if type(id) == "number" and id > 0 and not ws.special then
          local wins = hl.get_workspace_windows(tostring(id))
          if (wins and #wins > 0) or (cur and cur.id == id) then
            table.insert(ids, id)
          end
        end
      end
      if #ids == 0 then return end
      table.sort(ids)

      local idx
      for i, id in ipairs(ids) do
        if cur and id == cur.id then idx = i end
      end

      local target
      if idx then
        target = ids[(idx - 1 + ${toString dir}) % #ids + 1]
      else
        target = ${if dir > 0 then "ids[1]" else "ids[#ids]"}
      end
      hl.dispatch(hl.dsp.focus({ workspace = tostring(target) }))
    end
  '';
}
