local CorePackages = game:GetService("CorePackages")

local FFlagAXSpawnEffectSaveRoundTrip = require(CorePackages.Workspace.Packages.AvatarExperienceFlags).FFlagAXSpawnEffectSaveRoundTrip

local list = {
	"ClimbAnimation",
	"Face",
	"FallAnimation",
	"GraphicTShirt",
	"Head",
	"IdleAnimation",
	"JumpAnimation",
	"LeftArm",
	"LeftLeg",
	"Pants",
	"RightArm",
	"RightLeg",
	"RunAnimation",
	"Shirt",
	"SwimAnimation",
	"Torso",
	"WalkAnimation",
}

return function(instance)
	local result = {}

	for _, item in ipairs(list) do
		local entry = instance[item]
		if typeof(entry) == "number" and entry > 0 then
			table.insert(result, entry)
		elseif typeof(entry) == "string" and entry ~= "" then
			for match in entry:gmatch("([%d]+),?") do
				table.insert(result, tonumber(match))
			end
		end
	end

	local accessories = instance:GetAccessories(true)
	for _, accessory in ipairs(accessories) do
		table.insert(result, accessory.AssetId)
	end

	local children = instance:GetChildren()

	for _, child in children do
		if
			(
				child:IsA("MakeupDescription")
				or FFlagAXSpawnEffectSaveRoundTrip and child:IsA("AvatarEffectDescription")
			)
			and child.AssetId > 0
		then
			table.insert(result, child.AssetId)
		end
	end

	local emotes = instance:GetEmotes()
	local equippedEmotes = instance:GetEquippedEmotes()

	for _, equippedEmote in ipairs(equippedEmotes) do
		local emote = emotes[equippedEmote.Name]
		if emote then
			for _, v in ipairs(emote) do
				table.insert(result, v)
			end
		end
	end

	return result
end