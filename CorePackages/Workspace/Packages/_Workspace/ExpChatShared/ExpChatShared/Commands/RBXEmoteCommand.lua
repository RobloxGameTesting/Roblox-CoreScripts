local StarterPlayer = game:GetService("StarterPlayer")

local types = require(script.Parent.types)

local ExpChatShared = script:FindFirstAncestor("ExpChatShared")
local result = require(ExpChatShared.Logger):new("ExpChat/Command/Emote")

local set = {
	wave = true,
	point = true,
	dance = true,
	dance1 = true,
	dance2 = true,
	dance3 = true,
	laugh = true,
	cheer = true,
}
local function getDanceBasedOnRigType(localCharacter) -- 1 equivalent call inferred from this helper
	local danceBasedOnRigType
	local humanoid = localCharacter:FindFirstChildOfClass("Humanoid")
	if humanoid then
		if humanoid.RigType == Enum.HumanoidRigType.R15 then
			danceBasedOnRigType = "dance"
		elseif humanoid.RigType == Enum.HumanoidRigType.R6 then
			danceBasedOnRigType = "dance" .. math.random(1, 3)
		end
	end

	return danceBasedOnRigType
end

local function handleLegacyEmote(text: string, localCharacter)
	local success, result2 = pcall(function(): boolean
		local animate = localCharacter:FindFirstChild("Animate")
		if animate then
			local playEmote = animate:FindFirstChild("PlayEmote")
			if playEmote and playEmote:IsA("BindableFunction") then
				if text == "dance" then
					text = getDanceBasedOnRigType(localCharacter) -- inferred equivalent call
				end
				playEmote:Invoke(text)
				return true
			end
			result:debug("PlayEmote BindableFunction does not exist.")
		end

		return false
	end)

	if success and result2 then
		result:debug("Playing legacy emote successfully")
		return
	end
	return {
		key = "InGame.EmotesMenu.ErrorMessageNotSupported",
		metadata = "Roblox.Emote.Error.NotSupported",
	}
end

local function getValidEmoteOrResponse(humanoidDescription, text: string)
	local number = tonumber(text, 10)
	if number then
		local equippedEmotes = humanoidDescription:GetEquippedEmotes()
		if equippedEmotes[number] then
			return equippedEmotes[number].Name, nil
		end

		if not (number >= 1 and number <= 8) then
			return nil, {
				key = "CoreScripts.TextChat.Emote.Error.DoesNotExist",
				metadata = "Roblox.Emote.Error.DoesNotExist",
			}
		end

		return nil, {
			key = "CoreScripts.TextChat.Emote.Error.NotEquipped",
			metadata = "Roblox.Emote.Error.EmoteNotEquipped",
		}
	end

	local emotes = humanoidDescription:GetEmotes()
	for text2, _ in pairs(emotes) do
		if string.lower(text2) == text then
			return text2, nil
		end
	end

	return
		nil,
		{
			key = "CoreScripts.TextChat.Emote.Error.NotOwnedGeneric",
			metadata = "Roblox.Emote.Error.NotOwnedGeneric",
		}
end

return {
	name = script.Name,
	alias = { "/emote", "/e" },
	clientRun = function(object, _, text)
		local text2
		if string.sub(text, 1, 3):lower() == "/e " then
			text2 = string.sub(text, 4)
		elseif string.sub(text, 1, 7):lower() == "/emote " then
			text2 = string.sub(text, 8)
		end

		if not text2 then
			result:debug("No emote string given")
			return {
				key = "CoreScripts.TextChat.Emote.Error.DoesNotExist",
				metadata = "Roblox.Emote.Error.DoesNotExist",
			}
		end
		text2 = string.lower(text2)

		local localCharacter = object:getState().LocalCharacter
		if set[text2] then
			result:trace("Legacy emote found")
			return handleLegacyEmote(text2, localCharacter)
		end

		if not StarterPlayer.UserEmotesEnabled then
			result:debug("Experience does not have emotes enabled")
			return {
				key = "CoreScripts.TextChat.Emote.Error.NotEnabled",
				metadata = "Roblox.Emote.Error.UserEmotesNotEnabled",
			}
		end

		if not localCharacter then
			result:debug("No character loaded")
			return {
				key = "InGame.EmotesMenu.ErrorMessageTemporarilyUnavailable",
				metadata = "Roblox.Emote.Error.TemporarilyUnavailable",
			}
		end

		local animate = localCharacter:FindFirstChild("Animate")
		if not animate then
			result:debug("Animate script missing")
			return {
				key = "InGame.EmotesMenu.ErrorMessageNotSupported",
				metadata = "Roblox.Emote.Error.NotSupported",
			}
		end

		local humanoid = localCharacter:FindFirstChildOfClass("Humanoid")
		if not humanoid then
			result:debug("Humanoid missing")
			return {
				key = "InGame.EmotesMenu.ErrorMessageTemporarilyUnavailable",
				metadata = "Roblox.Emote.Error.TemporarilyUnavailable",
			}
		end
		if humanoid.RigType ~= Enum.HumanoidRigType.R15 then
			result:debug("Humanoid.RigType is not R15")
			return {
				key = "InGame.EmotesMenu.ErrorMessageSwitchToR15",
				metadata = "Roblox.Emote.Error.SwitchToR15",
			}
		end

		local humanoidDescription = humanoid:FindFirstChildOfClass("HumanoidDescription")
		if not humanoidDescription then
			result:debug("HumanoidDescription missing")
			return {
				key = "InGame.EmotesMenu.ErrorMessageNotSupported",
				metadata = "Roblox.Emote.Error.NotSupported",
			}
		end

		local validEmoteOrResponse, v = getValidEmoteOrResponse(humanoidDescription, text2)

		if not validEmoteOrResponse then
			result:debug("Could not find a valid emote within HumanoidDescription")
			return v
		end

		local success, result2 = pcall(function()
			return humanoid:PlayEmoteAsync(validEmoteOrResponse)
		end)
		if not success or not result2 then
			result:debug("Humanoid:PlayEmote encountered an error: {}", result2)
			return {
				key = "InGame.EmotesMenu.ErrorMessageAnimationPlaying",
				metadata = "Roblox.Emote.Error.AnimationPlaying",
			}
		end

		result:debug("Playing emote: {}", tostring(validEmoteOrResponse))

		return nil
	end,
}