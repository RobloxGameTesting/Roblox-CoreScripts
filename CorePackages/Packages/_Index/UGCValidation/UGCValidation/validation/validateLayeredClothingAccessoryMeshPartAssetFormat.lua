local Package = script.Parent.Parent

local Types = require(Package.util.Types)

local validateLayeredClothingAccessory = require(Package.validation.validateLayeredClothingAccessory)

local validateLayeredClothingAccessoryMeshPartAssetFormatMatch = require(Package.validation.validateLayeredClothingAccessoryMeshPartAssetFormatMatch)

local function validateLayeredClothingAccessoryMeshPartAssetFormat(part, p)
	assert(
		p.instances ~= nil,
		"instances required in validationContext for validateLayeredClothingAccessoryMeshPartAssetFormat"
	)

	local instances = p.instances

	local success, result = validateLayeredClothingAccessory(p)
	if not success then
		return false, result
	end

	local instance = instances[1]

	local success2, result2 = validateLayeredClothingAccessoryMeshPartAssetFormatMatch(
		instance,
		part,
		p
	)
	if not success2 then
		return false, result2
	end

	return true
end

return validateLayeredClothingAccessoryMeshPartAssetFormat