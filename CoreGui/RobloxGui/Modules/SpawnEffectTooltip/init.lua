local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local AppStorageService = game:GetService("AppStorageService")

local React = require(CorePackages.Packages.React)
local ReactRoblox = require(CorePackages.Packages.ReactRoblox)
local Foundation = require(CorePackages.Packages.Foundation)

local SpawnEffectTooltipApp = require(script.SpawnEffectTooltipApp)

local duration = game:DefineFastInt("SpawnEffectTooltipDelaySeconds", 3)

local defineFastInt = game:DefineFastInt("SpawnEffectTooltipMaxPollSeconds", 60)

local function hasSeenTooltip() -- 2 equivalent calls inferred from this helper
	local success, result = pcall(function()
		return AppStorageService:GetItem("HasSeenFirstSpawnEffect")
	end)
	return success and result == "true"
end

local function markTooltipSeen() -- 1 equivalent call inferred from this helper
	pcall(function()
		AppStorageService:SetItem("HasSeenFirstSpawnEffect", "true")
		AppStorageService:Flush()
	end)
end

local function showToast()
	local spawnEffectTooltip = Instance.new("ScreenGui")
	spawnEffectTooltip.Name = "SpawnEffectTooltip"
	spawnEffectTooltip.ResetOnSpawn = false
	spawnEffectTooltip.DisplayOrder = 10
	spawnEffectTooltip.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	spawnEffectTooltip.Parent = CoreGui

	local root = ReactRoblox.createRoot(spawnEffectTooltip)
	markTooltipSeen() -- inferred equivalent call

	root:render(React.createElement(Foundation.FoundationProvider, {
		colorMode = Foundation.Enums.ColorMode.Dark,
	}, {
		App = React.createElement(SpawnEffectTooltipApp, {
			onDismissed = function()
				task.defer(function()
					root:unmount()
					spawnEffectTooltip:Destroy()
				end)
			end,
		}),
	}))
end

local function init()
	if not game:GetEngineFeature("SpawnEffectPlayedSignal") or not game:GetEngineFeature("HasSeenFirstSpawnEffect") then
		return
	end

	local localPlayer = Players.LocalPlayer
	if not localPlayer then
		return
	end

	if not game:GetEngineFeature("ReadHasRobloxSubscriptionLua") or not localPlayer.HasRobloxSubscription then
		return
	elseif hasSeenTooltip() then -- inferred equivalent call
		return
	end

	local function hasSpawnEffectPlayed() -- 1 equivalent call inferred from this helper
		return localPlayer:HasSpawnEffectPlayed()
	end

	task.spawn(function()
		local sum = 0
		while not hasSpawnEffectPlayed() do -- inferred equivalent call
			if sum >= defineFastInt then
				return
			end
			task.wait(0.5)
			sum += 0.5
		end

		task.delay(duration, function()
			if not hasSeenTooltip() then -- inferred equivalent call
				showToast()
			end
		end)
	end)
end

return init