local Players = game:GetService("Players")

local defineFastFlag = game:DefineFastFlag("GetHumanoidDescriptionUpdatesV2B", false)

local getHumanoidDescription = script:FindFirstAncestor("GetHumanoidDescription")
local parent = getHumanoidDescription.Parent
local SharedFlags = require(parent.SharedFlags)
local GetFFlagGetHumanoidDescriptionUpdatesV2E = SharedFlags.GetFFlagGetHumanoidDescriptionUpdatesV2E

local _ = {
	ERR_RA_CHARACTER = "ERR_RA_CHARACTER",
	ERR_RA_HUMPLAYER = "ERR_RA_HUMPLAYER",
	ERR_RA_HUMOBJ = "ERR_RA_HUMOBJ",
	ERR_RA_HUMDESC = "ERR_RA_HUMDESC",
	OK = "OK",
}

local function callback(list)
	local result = {}
	for _, item in ipairs(list) do
		table.insert(result, {
			AccessoryType = item.AccessoryType.Value,
			AssetId = item.AssetId,
			IsLayered = item.IsLayered,
			Order = item.Order,
			Puffiness = item.Puffiness,
		})
	end
	return result
end

local function callback2(byName, list)
	local result = {}
	for _, item in ipairs(list) do
		local entry = byName[item.Name]
		if entry then
			local len = math.min(8, #entry)
			for i = 1, len do
				table.insert(result, entry[i])
			end
		end
	end
	return result
end

local function callback3(object)
	local result = {}
	local playingAnimationTracks = object:GetPlayingAnimationTracks()
	for _, playingAnimationTrack in playingAnimationTracks do
		local result2 = string.match(playingAnimationTrack.Animation.AnimationId, "(%d+)$")
		if result2 then
			table.insert(result, result2)
		end
		if #result >= 8 then
			break
		end
	end
	return result
end

local function getHumanoidDescription2(userId: number)
	local player = Players:GetPlayerByUserId(userId)

	local state = {
		BackAccessory = "",
		BodyTypeScale = 0,
		ClimbAnimation = 0,
		DepthScale = 0,
		Face = 0,
		FaceAccessory = "",
		FallAnimation = 0,
		FrontAccessory = "",
		GraphicTShirt = 0,
		HairAccessory = "",
		HatAccessory = "",
		Head = 0,
		HeadColor = { 0, 0, 0 },
		HeadScale = 0,
		HeightScale = 0,
		IdleAnimation = 0,
		JumpAnimation = 0,
		LeftArm = 0,
		LeftArmColor = { 0, 0, 0 },
		LeftLeg = 0,
		LeftLegColor = { 0, 0, 0 },
		MoodAnimation = 0,
		NeckAccessory = "",
		Pants = 0,
		ProportionScale = 0,
		RightArm = 0,
		RightArmColor = { 0, 0, 0 },
		RightLeg = 0,
		RightLegColor = { 0, 0, 0 },
		RunAnimation = 0,
		Shirt = 0,
		ShouldersAccessory = "",
		SwimAnimation = 0,
		Torso = 0,
		TorsoColor = { 0, 0, 0 },
		WaistAccessory = "",
		WalkAnimation = 0,
		WidthScale = 0,
	}

	if not player then
		return state, "ERR_RA_HUMPLAYER"
	end

	local character = player.Character

	if not character then
		return state, "ERR_RA_CHARACTER"
	end

	local humanoid = character:WaitForChild("Humanoid", 1)

	if not humanoid then
		return state, "ERR_RA_HUMOBJ"
	end

	local success, result = pcall(function()
		return (humanoid:GetAppliedDescription())
	end)
	if not success then
		return state, "ERR_RA_HUMOBJ"
	end

	if not result then
		return state, "ERR_RA_HUMDESC"
	end

	local fieldErrorCount = 0

	local function callback4(key)
		if typeof(result[key]) == "Color3" then
			state[key] = {
				result[key].R,
				result[key].G,
				result[key].B,
			}
		else
			state[key] = result[key]
		end
	end

	for k, _ in pairs(state) do
		local success2 = pcall(callback4, k)

		if not success2 then
			fieldErrorCount += 1
		end
	end

	local success2, accessories = pcall(result.GetAccessories, result, false)
	if success2 then
		local success3, result2 = pcall(callback, accessories)
		if success3 then
			state.AccessoryBlob = result2
		else
			fieldErrorCount += 1
		end
	else
		fieldErrorCount += 1
	end

	if defineFastFlag then
		local success3, emotes = pcall(result.GetEmotes, result)
		if success3 then
			state.Emotes = emotes
		else
			fieldErrorCount += 1
		end
	end

	local success3, equippedEmotes = pcall(result.GetEquippedEmotes, result)
	local success4, emotes = pcall(result.GetEmotes, result)

	if success3 and success4 then
		local success5, result2 = pcall(callback2, emotes, equippedEmotes)
		if success5 then
			state.Emotes = result2

			if GetFFlagGetHumanoidDescriptionUpdatesV2E() then
				local success6, result3 = pcall(callback3, humanoid)

				if success6 then
					state.CurrentlyPlayingAnimationIds = result3
				else
					fieldErrorCount += 1
				end
			end
		end
	else
		fieldErrorCount += 1
	end

	state.FieldErrorCount = fieldErrorCount

	return state, "OK"
end

return getHumanoidDescription2