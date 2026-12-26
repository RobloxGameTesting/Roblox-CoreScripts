local Package = script.Parent.Parent.Parent

local Cryo = require(Package.Parent.Cryo)

local Constants = require(Package.Constants)
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local valueToString = require(Package.util.valueToString)

local PropertyRequirementsValid = {
	categories = {
		ValidationEnums.UploadCategory.TORSO_AND_LIMBS,
		ValidationEnums.UploadCategory.DYNAMIC_HEAD,
		ValidationEnums.UploadCategory.LAYERED_CLOTHING,
		ValidationEnums.UploadCategory.EYEBROW_EYELASH,
		ValidationEnums.UploadCategory.RIGID_ACCESSORY,
		ValidationEnums.UploadCategory.MAKEUP,
	},
	requiredData = {
		ValidationEnums.SharedDataMember.rootInstance,
		ValidationEnums.SharedDataMember.uploadEnum,
	},
	expectedFailures = {},
}
local function comparitorMethodImpl(p: number, p2: number, comparisonMethod: string)
	if comparisonMethod == Constants.COMPARISON_METHODS.SMALLER then
		return p < p2
	elseif comparisonMethod == Constants.COMPARISON_METHODS.SMALLER_EQ then
		return p <= p2
	elseif comparisonMethod == Constants.COMPARISON_METHODS.FUZZY_EQ then
		return math.abs(p - p2) <= 0.00001
	elseif comparisonMethod == Constants.COMPARISON_METHODS.EXACT_EQ then
		return p == p2
	elseif comparisonMethod == Constants.COMPARISON_METHODS.GREATER_EQ then
		return p >= p2
	elseif comparisonMethod == Constants.COMPARISON_METHODS.GREATER then
		return p > p2
	end

	error("Invalid comparitor method: " .. comparisonMethod)
end

local function doesPropertyMatchExpectations(color, value, comparisonMethod: string)
	if value == Cryo.None then
		return color == nil
	end

	if typeof(value) == "table" and comparisonMethod == Constants.COMPARISON_METHODS.FOUND_IN then
		local v = false
		for _, value2 in value do
			v = v or doesPropertyMatchExpectations(color, value2, Constants.COMPARISON_METHODS.EXACT_EQ)
		end
		return v
	end

	if typeof(color) ~= typeof(value) then
		return false
	end

	if typeof(value) == "number" then
		return comparitorMethodImpl(color, value, comparisonMethod)
	elseif typeof(value) == "Vector3" then
		return comparitorMethodImpl(color.X, value.X, comparisonMethod)
			and comparitorMethodImpl(color.Y, value.Y, comparisonMethod)
			and comparitorMethodImpl(color.Z, value.Z, comparisonMethod)
	elseif typeof(value) == "Color3" then
		return comparitorMethodImpl(color.R, value.R, comparisonMethod)
			and comparitorMethodImpl(color.G, value.G, comparisonMethod)
			and comparitorMethodImpl(color.B, value.B, comparisonMethod)
	end

	return color == value
end

local function extractSubProperty(kind: string, cframe) -- 1 equivalent call inferred from this helper
	if typeof(cframe) == "CFrame" and kind == "PositionMagnitude" then
		return true, cframe.Position.Magnitude
	elseif typeof(cframe) == "CFrame" and kind == "Orientation" then
		return true, Vector3.new(cframe:ToOrientation())
	elseif typeof(cframe) == "CFrame" and kind == "Position" then
		return true, cframe.Position
	end

	return false
end

local function getAllActiveTestsOnProperty(assetType, propertyName: string, result, items)
	if typeof(items) ~= "table" then
		return { { propertyName, result, items, Constants.COMPARISON_METHODS.FUZZY_EQ } }
	end

	for k, list in items do
		if k == Constants.INCLUSION_METHODS.INCLUSION_LIST then
			if table.find(list, assetType) == nil then
				return {}
			end
		elseif k == Constants.INCLUSION_METHODS.EXCLUSION_LIST and table.find(list, assetType) ~= nil then
			return {}
		end
	end

	local result2 = {}
	for _, comparisonMethod in Constants.COMPARISON_METHODS do
		if items[comparisonMethod] ~= nil then
			table.insert(result2, { propertyName, result, items[comparisonMethod], comparisonMethod })
		end
	end

	local i = 1
	while items[i] ~= nil do
		local allActiveTestsOnProperty = getAllActiveTestsOnProperty(assetType, propertyName, result, items[i])
		table.move(allActiveTestsOnProperty, 1, #allActiveTestsOnProperty, #result2 + 1, result2)

		i += 1
	end
	for k, item in items do
		local subProperty, result3 = extractSubProperty(k, result) -- inferred equivalent call
		if subProperty then
			local allActiveTestsOnProperty = getAllActiveTestsOnProperty(assetType, k, result3, item)

			for _, v in allActiveTestsOnProperty do
				v[1] = propertyName .. "." .. v[1]
				table.insert(result2, v)
			end
		end
	end

	return result2
end

function PropertyRequirementsValid.run(call, p)
	local rootInstance = p.rootInstance
	local assetType = p.uploadEnum.assetType

	local descendants = rootInstance:GetDescendants()
	table.insert(descendants, rootInstance)

	for _, descendant in descendants do
		for className, property in Constants.PROPERTIES do
			if descendant:IsA(className) then
				for propertyName, items in property do
					local success, result = pcall(function()
						return descendant[propertyName]
					end)

					if success then
						local allActiveTestsOnProperty = getAllActiveTestsOnProperty(
							assetType,
							propertyName,
							result,
							items
						)

						for _, list in allActiveTestsOnProperty do
							local propertyName2, color, value, comparisonMethod = table.unpack(list)
							if not doesPropertyMatchExpectations(color, value, comparisonMethod) then
								call:fail(ErrorSourceStrings.Keys.PropertyValueInvalid, {
									PropertyName = propertyName2,
									InstancePath = descendant:GetFullName(),
									ComparisonMethod = comparisonMethod,
									ExpectedValue = valueToString(value),
								})
							end
						end
					else
						call:fail(ErrorSourceStrings.Keys.PropertyNotFound, {
							PropertyName = propertyName,
							InstancePath = descendant:GetFullName(),
						})
					end
				end
			end
		end
	end
end

return PropertyRequirementsValid