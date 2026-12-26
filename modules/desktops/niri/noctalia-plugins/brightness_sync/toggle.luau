--!nonstrict
-- Toggles Noctalia's own brightness.sync_all_monitors, which applies every brightness
-- change to all screens. Can also be bound to a key:
--   noctalia msg plugin alexbmj/brightness_sync:toggle focused toggle

local SETTING = "brightness.sync_all_monitors"

local screens = #noctalia.outputs()

-- Linking only affects later changes, a step of 0 applies one screen's level to all of them
local function align(output)
  noctalia.runAsync({ "noctalia", "msg", "brightness-up", output, "0" })
end

-- There is nothing to link without at least two screens that have a brightness control
local function available()
  local backlights = noctalia.listDir("/sys/class/backlight") or {}
  return #noctalia.outputs() > 1 and #backlights > 1
end

local function render()
  local linked = noctalia.getSetting(SETTING) == true
  barWidget.setGlyph(if linked then "link" else "unlink")
  barWidget.setTooltip(if linked then "Screen brightness: linked" else "Screen brightness: separate")
  barWidget.setVisible(available())
end

local function toggle()
  local link = noctalia.getSetting(SETTING) ~= true
  -- Not available in the callback, the config change clears it
  local output = barWidget.outputName() or "current"
  noctalia.runAsync({ "noctalia", "msg", "config-set", SETTING, tostring(link) }, function(result)
    if result.exitCode ~= 0 then
      noctalia.notifyError("Brightness Sync", result.stdout)
    elseif link then
      align(output)
    end
  end)
end

-- Screens can be turned on and off, there is no callback for it
function update()
  noctalia.setUpdateInterval(2000)
  local count = #noctalia.outputs()
  local output = barWidget.outputName()
  if count > screens and output and noctalia.getSetting(SETTING) == true then
    align(output)
  end
  screens = count
  render()
end

function onConfigChanged()
  render()
end

function onClick()
  toggle()
end

function onIpc(event)
  if event == "toggle" then
    toggle()
  end
end

render()
