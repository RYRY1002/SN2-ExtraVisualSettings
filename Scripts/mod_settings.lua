local Config = require("config")

local MOD_NAME = "ExtraVisualSettings"

local ModSettingsDir = "./ue4ss/Mods/SN2ModSettings"
local ManifestPath = ModSettingsDir .. "/registrations/" .. MOD_NAME .. ".lua"
local SavedPath = ModSettingsDir .. "/saved/" .. MOD_NAME .. ".lua"

local ModSettings = {}

local manifest = [=[
return {
  name= "ExtraVisualSettings",
  display = "Extra Visual Settings",
  version = "1.0.0",
  github = "RYRY1002/SN2-ExtraVisualSettings",
  settings = {
    { key="MotionBlurTargetFPS", title="Motion Blur Target FPS",
      description="Set the target FPS for motion blur velocity scaling. 0 = (Recommended) Moving average of current frame rate between 1 and 120 fps.",
      type="slider", default=30.0, min=0.0, max=144.0, step=1.0, format="integer" },
    { key="MotionBlurMax", title="Motion Blur Max",
      description="Set the maximum motion blur length, in percentage of the screen's width.",
      type="slider", default=1.0, min=0.0, max=5.0, step=0.01, format="percent" },
    { key="MotionBlurScale", title="Motion Blur Scale",
      description="Artifically scale the motion blur length. 1.0 = No change, 0.5 = Half as long, 2.0 = Twice as long.",
      type="slider", default=1.0, min=0.0, max=5.0, step=0.01, format="float" },
    { key="HDREnable", title="Enable HDR",
      description="Enable or disable HDR output. Does not require a restart. This will have no effect unless HDR is enabled in Window's display settings.",
      type="toggle", default=false },
    { key="HDRMaxLuminance", title="HDR Max Luminance",
      description="Maximum display output, in nits (cd/m^2). If you don't know how bright your display is, go to Windows Settings -> System -> Display -> Advanced display and look for peak brightness. You can use the arrow keys while in the main menu to finely adjust this setting.",
      type="slider", default=420.0, min=400.0, max=1400.0, step=1.0, format="integer", enabled_by="HDREnable" },
    { key="HDRMidLuminance", title="HDR Mid Luminance",
      description="Display output, in nits (cd/m^2), for 18% gray. This controls the overall brightness curve of HDR content. A good starting point is around 10-20% of your max luminance.",
      type="slider", default=20.0, min=1.0, max=100.0, step=1.0, format="integer", enabled_by="HDREnable" },
    { key="HDRUILuminance", title="HDR UI Luminance",
      description="Display output, in nits (cd/m^2), for UI elements. This controls the brightness of UI elements when HDR is enabled. 200 nits should work well in most viewing conditions, but you may want to increase it if you find the UI too dim or decrease it if you find the UI too bright.",
      type="slider", default=200.0, min=1.0, max=1400.0, step=1.0, format="integer", enabled_by="HDREnable" },
    { key="HDROutputDevice", title="HDR Output Device",
      description="Format of the display. If you don't know what this means, you should set it to 5 if your max luminance is below 1000 nits, or 6 if it's above 1000 nits. This is set to 0 when HDR is off.",
      type="slider", default=5.0, min=0.0, max=9.0, step=1.0, format="integer", enabled_by="HDREnable" },
    { key="HDRColorGamut", title="HDR Color Gamut",
      description="Color gamut of the display. If you don't know what this means, you should leave it at 3. This is set to 0 when HDR is off.",
      type="slider", default=3.0, min=0.0, max=4.0, step=1.0, format="integer", enabled_by="HDREnable" }
  }
}]=]

local function WriteManifest(path, body)
  local dir = path:match("(.*[/\\])")
  os.execute('mkdir "' .. dir:gsub("/", "\\") .. '" 2>nul')
  local f = io.open(path, "w")
  if not f then return false end
  f:write(body); f:close()
  return true
end
WriteManifest(ManifestPath, manifest)

function ModSettings.LoadFromShared()
  if not ModRef then return false end
  local changed = false
  for k in pairs(Config) do
    local v = ModRef:GetSharedVariable("SN2ModSettings/" .. MOD_NAME .. "/" .. k)
    if v ~= nil and type(v) == type(Config[k]) and Config[k] ~= v then
      Config[k] = v
      changed = true
    end
  end
  return changed
end

return ModSettings