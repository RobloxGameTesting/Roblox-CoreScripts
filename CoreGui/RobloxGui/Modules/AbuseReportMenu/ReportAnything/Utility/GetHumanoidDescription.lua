local AbuseReportMenu = script:FindFirstAncestor("AbuseReportMenu")
local GetFFlagGetHumanoidDescriptionUpdates = require(AbuseReportMenu.Flags.GetFFlagGetHumanoidDescriptionUpdates)
local defineFastFlag = game:DefineFastFlag("GetHumanoidDescriptionUpdatesV2A", false)

local CorePackages = game:GetService("CorePackages")
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local GetFFlagGetHumanoidDescriptionUpdatesV2E = SharedFlags.GetFFlagGetHumanoidDescriptionUpdatesV2E

local Players = game:GetService("Players")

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

local function getHumanoidDescription(userId: number)
	local player = Players:GetPlayerByUserId(userId)

	local result = {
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
		return result, "ERR_RA_HUMPLAYER"
	end

	local character = player.Character

	if not character then
		return result, "ERR_RA_CHARACTER"
	end

	local humanoid = character:WaitForChild("Humanoid", 1)

	if not humanoid then
		return result, "ERR_RA_HUMOBJ"
	end

	local v

	if GetFFlagGetHumanoidDescriptionUpdates() then
		local success
		success, v = pcall(function()
			return (humanoid:GetAppliedDescription())
		end)
		if not success then
			return result, "ERR_RA_HUMOBJ"
		end
	else
		v = humanoid:GetAppliedDescription()
	end

	if not v then
		return result, "ERR_RA_HUMDESC"
	end

	local fieldErrorCount = 0

	if GetFFlagGetHumanoidDescriptionUpdates() then
		local function callback4(key)
			if typeof(v[key]) == "Color3" then
				result[key] = {
					v[key].R,
					v[key].G,
					v[key].B,
				}
			else
				result[key] = v[key]
			end
		end

		for k, _ in pairs(result) do
			local success = pcall(callback4, k)

			if not success then
				fieldErrorCount += 1
			end
		end

		local success, accessories = pcall(v.GetAccessories, v, false)
		if success then
			local success2, result2 = pcall(callback, accessories)
			if success2 then
				result.AccessoryBlob = result2
			else
				fieldErrorCount += 1
			end
		else
			fieldErrorCount += 1
		end

		if defineFastFlag then
			local success2, emotes = pcall(v.GetEmotes, v)
			if success2 then
				result.Emotes = emotes
			else
				fieldErrorCount += 1
			end
		end

		local success2, equippedEmotes = pcall(v.GetEquippedEmotes, v)
		local success3, emotes = pcall(v.GetEmotes, v)

		if success2 and success3 then
			local success4, result2 = pcall(callback2, emotes, equippedEmotes)
			if success4 then
				result.Emotes = result2

				if GetFFlagGetHumanoidDescriptionUpdatesV2E() then
					local success5, result3 = pcall(callback3, humanoid)

					if success5 then
						result.CurrentlyPlayingAnimationIds = result3
					else
						fieldErrorCount += 1
					end
				end
			end
		else
			fieldErrorCount += 1
		end

		result.FieldErrorCount = fieldErrorCount
	else
		pcall(function()
			for k, _ in pairs(result) do
				if typeof(v[k]) == "Color3" then
					result[k] = {
						v[k].R,
						v[k].G,
						v[k].B,
					}
				else
					result[k] = v[k]
				end
			end
		end)
	end

	return result, "OK"
end

return { getHumanoidDescription = getHumanoidDescription }