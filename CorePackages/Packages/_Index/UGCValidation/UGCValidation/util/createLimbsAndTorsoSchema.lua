local Package = script.Parent.Parent

local Constants = require(Package.Constants)

local Types = require(Package.util.Types)
local createIndividualBodyPartSchema = require(Package.util.createIndividualBodyPartSchema)

local function createLimbsAndTorsoSchema(key, p: string, p2)
	local entry = Constants.ASSET_TYPE_INFO[key]

	local folder = {
		ClassName = "Folder",
		Name = { p },
		_children = {},
	}

	for k in pairs(entry.subParts) do
		local individualBodyPartSchema = createIndividualBodyPartSchema(key, k, p2)
		table.insert(folder._children, individualBodyPartSchema)
	end
	return folder
end

return createLimbsAndTorsoSchema