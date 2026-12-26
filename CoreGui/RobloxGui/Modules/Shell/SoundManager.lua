local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")

local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:FindFirstChild("RobloxGui")
local Modules = RobloxGui:FindFirstChild("Modules")
local Shell = Modules:FindFirstChild("Shell")

local Utility = require(Shell:FindFirstChild("Utility"))

local dict = {
	BackgroundLoop = "RobloxMusic.ogg",

	Error = "Error.mp3",
	ButtonPress = "ButtonPress.mp3",
	MoveSelection = "MoveSelection.mp3",
	OverlayOpen = "OverlayOpen.mp3",
	PopUp = "PopUp.mp3",
	PurchaseSuccess = "PurchaseSuccess.mp3",
	ScreenChange = "ScreenChange.mp3",
	SideMenuSlideIn = "SideMenuSlideIn.mp3",
}

local dict2 = {}

local function EaseOutCirc(t, start, change, duration)
	t /= duration
	t -= 1
	return change * math.sqrt(1 - t * t) + start
end

local function IsGameRunning()
	if
		not UserSettings().GameSettings:InStudioMode()
		or game:GetService("UserInputService"):GetPlatform() == Enum.Platform.Windows
	then
		return true
	end
	return RunService:IsRunning()
end

function GetSoundManager()
	local soundManager = {}

	soundManager.SoundHolder = nil

	local volumes = {}

	local function FindSoundObjectForName(key) -- 1 equivalent call inferred from this helper
		if dict2[key] then
			local soundObject = table.remove(dict2[key], 1)
			if soundObject then
				table.insert(dict2[key], soundObject)
				return soundObject
			end
		end
	end

	function soundManager:CreateSound(name)
		local entry = dict[name]
		local soundId = "rbxasset://sounds/ui/Shell/" .. entry

		local sound = Instance.new("Sound")
		sound.Name = name
		sound.SoundId = soundId

		return sound
	end

	function soundManager:Play(key, volume, looped, pitch, ...)
		local v

		if dict[key] then
			local soundObject = FindSoundObjectForName(key) -- inferred equivalent call
			if soundObject then
				soundObject.Volume = volume or 1

				soundObject.Looped = looped or false
				soundObject.Pitch = pitch or 1

				soundObject:Play(...)

				volumes[soundObject] = soundObject.Volume
				if not IsGameRunning() then
					soundObject.Volume = 0
				end

				v = soundObject
			end
		else
			spawn(function()
				error("Unable to find sound: " .. tostring(key))
			end)
		end

		return v
	end

	function soundManager:IsPlaying(childName)
		local child = soundManager.SoundHolder:FindFirstChild(childName)
		if child then
			return child.IsPlaying
		end
		return false
	end

	function soundManager:Stop(childName, ...)
		if soundManager.SoundHolder and dict[childName] then
			local child = soundManager.SoundHolder:FindFirstChild(childName)
			if child then
				child:Stop()
			end
		end
	end

	function soundManager:TweenSound(p, volume, p2)
		volumes[p] = nil
		Utility.PropertyTweener(
			p,
			"Volume",
			p.Volume,
			volume,
			p2,
			function(...)
				return IsGameRunning() and Utility.EaseInOutQuad(...) or 0
			end,
			true,
			function()
				volumes[p] = volume
			end
		)
	end

	local function Initialize()
		local appShellSounds = Instance.new("Folder")
		appShellSounds.Name = "AppShellSounds"
		appShellSounds.Parent = CoreGui

		soundManager.SoundHolder = appShellSounds

		for name, _ in pairs(dict) do
			local folder = Instance.new("Folder")
			folder.Name = name
			folder.Parent = soundManager.SoundHolder

			dict2[name] = {}
			for _ = 1, 3 do
				local sound = soundManager:CreateSound(name)
				sound.Parent = folder
				table.insert(dict2[name], sound)
			end
		end

		local currentSelectedCoreObject
		GuiService:GetPropertyChangedSignal("SelectedCoreObject"):connect(function()
			local selectedCoreObject = GuiService.SelectedCoreObject
			if selectedCoreObject and currentSelectedCoreObject then
				local moveSelection = selectedCoreObject:FindFirstChild("MoveSelection")
				if moveSelection and moveSelection:IsA("Sound") then
					moveSelection.Volume = 0.35
					moveSelection:Play()
				end
			end
			currentSelectedCoreObject = selectedCoreObject
		end)

		if not IsGameRunning() then
			spawn(function()
				while not IsGameRunning() do
					wait(0.1)
				end
				for k, volume in pairs(volumes) do
					k.Volume = volume
				end
			end)
		end
	end

	Initialize()

	return soundManager
end

return GetSoundManager()