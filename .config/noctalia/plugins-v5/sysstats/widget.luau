--!nonstrict
local BATTERY = "/sys/class/power_supply/BAT0/"

-- hwmon numbering changes between boots, so find amdgpu by name.
local gpuHwmon
for _, dir in noctalia.listDir("/sys/class/hwmon") or {} do
  local path = "/sys/class/hwmon/" .. dir .. "/"
  if string.find(noctalia.readFile(path .. "name") or "", "^amdgpu") then
    gpuHwmon = path
  end
end

noctalia.setUpdateInterval(2000)

function update()
  noctalia.setGpuMonitoring(true)
  local stats = noctalia.systemStats()
  if not stats then
    return
  end

  -- On battery this is the whole laptop's draw. Plugged in, the battery only reports its
  -- charge rate (0 W when full), so show the chip's package power instead.
  local onBattery = string.find(noctalia.readFile(BATTERY .. "status") or "", "^Discharging") ~= nil
  local microwatts = nil
  if onBattery then
    microwatts = tonumber((noctalia.readFile(BATTERY .. "power_now")) or "")
  elseif gpuHwmon then
    microwatts = tonumber((noctalia.readFile(gpuHwmon .. "power1_average")) or "")
      or tonumber((noctalia.readFile(gpuHwmon .. "power1_input")) or "")
  end

  local capacity = tonumber((noctalia.readFile(BATTERY .. "capacity")) or "")
  local gpuUsage = stats.gpu.usagePercent
  local temp = math.max(stats.cpu.tempC or 0, stats.gpu.tempC or 0)
  -- Memory reserved for the GPU in the BIOS isn't part of system RAM, so add what's used of it.
  local memoryGiB = stats.ram.usedMb / 1024 + (stats.gpu.vramUsedBytes or 0) / 1024 ^ 3

  local children = {}
  for _, item in {
    { if onBattery then "battery-4" else "plug", if capacity then string.format("%d%%", capacity) else "--" },
    { "bolt-filled", if microwatts then string.format("%.0fW", microwatts / 1e6) else "--" },
    "|",
    { "cpu-usage", string.format("%.0f%%", stats.cpu.usagePercent) },
    { "gpu-usage", if gpuUsage then string.format("%.0f%%", gpuUsage) else "--" },
    { "temperature", if temp > 0 then string.format("%.0f°C", temp) else "--" },
    { "memory", string.format("%.1fG", memoryGiB) },
  } do
    table.insert(
      children,
      if item == "|"
        then ui.label({ text = "|", color = "outline" })
        else ui.row({ gap = 4, align = "center" }, {
          ui.glyph({ name = item[1] }),
          ui.label({ text = item[2] }),
        })
    )
  end
  barWidget.render(ui.row({ gap = 8, align = "center" }, children))
end

function onClick()
  noctalia.togglePanel("local/sysstats:panel")
end
