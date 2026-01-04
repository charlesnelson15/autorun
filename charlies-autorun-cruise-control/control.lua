local function ensure_player_state(player_index)
  storage.bcc = storage.bcc or {}
  storage.bcc[player_index] = storage.bcc[player_index] or { enabled = false }
  return storage.bcc[player_index]
end

script.on_init(function()
  storage.bcc = {}
end)

script.on_configuration_changed(function(_)
  storage.bcc = storage.bcc or {}
end)

script.on_event("bcc-toggle-cruise", function(e)
  local player = game.get_player(e.player_index)
  if not (player and player.valid) then return end

  local st = ensure_player_state(e.player_index)
  st.enabled = not st.enabled
end)

script.on_event(defines.events.on_tick, function()
  if not storage.bcc then return end

  for player_index, st in pairs(storage.bcc) do
    if st.enabled then
      local player = game.get_player(player_index)
      if not (player and player.valid) then
        storage.bcc[player_index] = nil
      else
        if player.vehicle and player.vehicle.valid then
          local rs = player.riding_state
          if rs.acceleration == defines.riding.acceleration.braking
             or rs.acceleration == defines.riding.acceleration.reversing then
            st.enabled = false
          else
            player.riding_state = {
              acceleration = defines.riding.acceleration.accelerating,
              direction = rs.direction
            }
          end
        else
          st.enabled = false
        end
      end
    end
  end
end)
