local Package = script.Parent.Parent
local parent = Package.Parent

local Dash = require(parent.Dash)

local CaptureType = require(Package.Enums.CaptureType)
local Types = require(Package.Types)

local v = {
	contentId = "rbxasset://textures/AvatarEditorImages/AvatarEditor.png",
	filePath = "c://some/path/to/2231221_1818_1234598400000.png",
	type = CaptureType.Screenshot,
}

local v2 = {
	contentId = "rbxasset://textures/AvatarEditorImages/AvatarEditor_LightTheme.png",
	filePath = "c://some/path/to/2231221_14375697_1653030000000.png",
	type = CaptureType.Screenshot,
}

local v3 = {
	CaptureType = Enum.CaptureType.Screenshot,
	SourceUniverseId = 1,
	SourcePlaceId = 1,
	LocalId = "123",
	CaptureTime = DateTime.fromUnixTimestampMillis(1_653_030_000_000),
}

local v4 = {
	CaptureType = Enum.CaptureType.Video,
	SourceUniverseId = 2,
	SourcePlaceId = 2,
	LocalId = "321",
	CaptureTime = DateTime.fromUnixTimestampMillis(1_653_030_000_000),
	TimeLength = 10,
}

local list = {
	v,
	v2,
}

local list2 = {
	v3,
	v4,
}

return function(count: number, flag: boolean?)
	local result = {}
	if flag then
		for i = 1, count do
			local joined = Dash.joinDeep(list2[i % #list2 + 1], {})
			table.insert(result, joined)
		end
	else
		for i = 1, count do
			local joined = Dash.joinDeep(list[i % #list + 1], {})
			local text = string.sub(joined.contentId, 21)
			local count2 = math.floor(i / #list)

			joined.contentId = "rbxasset://textures/" .. ("/./"):rep(count2) .. text
			table.insert(result, joined)
		end
	end

	return result
end