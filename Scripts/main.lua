local UEHelpers = require("UEHelpers")
local Config = require("config")
local ModSettings = require("mod_settings")

ModSettings.LoadFromShared()

local Kismet = nil
local function ExecuteCommand(cmd)
    local start = os.clock()
    pcall(function()
        if not Kismet or not Kismet:IsValid() then
            Kismet = StaticFindObject("/Script/Engine.Default__KismetSystemLibrary")
        end
        local World = UEHelpers.GetWorld()
        if Kismet and Kismet:IsValid() and World and World:IsValid() then
            Kismet:ExecuteConsoleCommand(World, cmd, nil)
            print(string.format("[ExtraVisualSettings] Executed command: " .. cmd))
        end
    end)
end

local MotionBlur = {
    lastMotionBlurTargetFPS = nil,
    lastMotionBlurMax = nil,
    lastMotionBlurScale = nil,
}
function MotionBlur.Apply()
    ExecuteInGameThread(function()
        if Config.MotionBlurTargetFPS ~= MotionBlur.lastMotionBlurTargetFPS then
            ExecuteCommand("r.MotionBlur.TargetFPS " .. tostring(Config.MotionBlurTargetFPS))
        end
        MotionBlur.lastMotionBlurTargetFPS = Config.MotionBlurTargetFPS
        if Config.MotionBlurMax ~= MotionBlur.lastMotionBlurMax then
            ExecuteCommand("r.MotionBlur.Max " .. tostring(Config.MotionBlurMax))
        end
        MotionBlur.lastMotionBlurMax = Config.MotionBlurMax
        if Config.MotionBlurScale ~= MotionBlur.lastMotionBlurScale then
            ExecuteCommand("r.MotionBlur.Scale " .. tostring(Config.MotionBlurScale))
        end
        MotionBlur.lastMotionBlurScale = Config.MotionBlurScale
    end)
end

local HDR = {
    lastHDREnable = nil,
    lastHDRMaxLuminance = nil,
    lastHDRMidLuminance = nil,
    lastHDRUILuminance = nil,
    lastHDROutputDevice = nil,
    lastHDRColorGamut = nil,
    hasHDRBeenAppliedOnce = false,
}
function HDR.Apply()
    ExecuteInGameThread(function()
        if HDR.lastHDREnable ~= Config.HDREnable then
            ExecuteCommand("r.HDR.EnableHDROutput " .. tostring(Config.HDREnable and 1 or 0))
        end
        HDR.lastHDREnable = Config.HDREnable
        if HDR.lastHDRMaxLuminance ~= Config.HDRMaxLuminance then
            ExecuteCommand("r.HDR.Display.MaxLuminance " .. tostring(Config.HDRMaxLuminance))
        end
        HDR.lastHDRMaxLuminance = Config.HDRMaxLuminance
        if HDR.lastHDRMidLuminance ~= Config.HDRMidLuminance then
            ExecuteCommand("r.HDR.Display.MidLuminance " .. tostring(Config.HDRMidLuminance))
        end
        HDR.lastHDRMidLuminance = Config.HDRMidLuminance
        if HDR.lastHDRUILuminance ~= Config.HDRUILuminance then
            ExecuteCommand("r.HDR.Display.UI.Luminance " .. tostring(Config.HDRUILuminance))
        end
        HDR.lastHDRUILuminance = Config.HDRUILuminance
        if HDR.lastHDROutputDevice ~= Config.HDROutputDevice then
            ExecuteCommand("r.HDR.Display.OutputDevice " .. tostring(math.ceil(Config.HDROutputDevice)))
        end
        HDR.lastHDROutputDevice = Config.HDROutputDevice
        if HDR.lastHDRColorGamut ~= Config.HDRColorGamut then
            ExecuteCommand("r.HDR.Display.ColorGamut " .. tostring(math.ceil(Config.HDRColorGamut)))
        end
        HDR.lastHDRColorGamut = Config.HDRColorGamut
        
        if HDR.hasHDRBeenAppliedOnce == false then
            -- These two are required to make UI display in HDR, but they do not need to be configured by the user, so they are hardcoded here.
            ExecuteCommand("r.HDR.UI.CompositeMode 1")
            ExecuteCommand("r.HDR.UI.Level 1")
            HDR.hasHDRBeenAppliedOnce = true
        else
            HDR.hasHDRBeenAppliedOnce = true
        end
    end)
end

LoopAsync(1000, function()
    ModSettings.LoadFromShared(Config)
    MotionBlur.Apply()
    HDR.Apply()
end)

