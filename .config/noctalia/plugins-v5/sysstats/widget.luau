--!nonstrict
noctalia.setUpdateInterval(2000)

function update()
  noctalia.setGpuMonitoring(true)
  local stats = noctalia.systemStats()
  if not stats then
    return
  end

  -- power and mem are published by service.luau; sampler.py explains what they cover.
  local power = noctalia.state.get("power") or {}
  local gpuUsage = stats.gpu.usagePercent
  local temp = math.max(stats.cpu.tempC or 0, stats.gpu.tempC or 0)
  local mem = noctalia.state.get("mem")

  -- Glyph, text, and the width of two digits plus the unit, so the bar doesn't shift around.
  local children = {}
  for _, item in {
    { if power.onBattery then "battery-4" else "plug", if power.battery then string.format("%d%%", power.battery) else "--", 33 },
    { "bolt-filled", if power.watts then string.format("%.0fW", power.watts) else "--", 33 },
    { "cpu-usage", string.format("%.0f%%", stats.cpu.usagePercent), 33 },
    { "gpu-usage", if gpuUsage then string.format("%.0f%%", gpuUsage) else "--", 33 },
    { "temperature", if temp > 0 then string.format("%.0f°C", temp) else "--", 36 },
    { "memory", if mem and mem.used then string.format("%.0fG", mem.used / 1024 ^ 3) else "--", 29 },
  } do
    table.insert(children, ui.row({ gap = 4, align = "center" }, {
      ui.glyph({ name = item[1] }),
      ui.row({ minWidth = item[3] }, { ui.label({ text = item[2] }) }),
    }))
  end
  barWidget.render(ui.row({ gap = 8, align = "center" }, children))
end

function onClick()
  noctalia.togglePanel("local/sysstats:panel")
end
