local Package = script.Parent.Parent

local Types = require(Package.util.Types)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local function checkName(name, name2: string): boolean -- 2 equivalent calls inferred from this helper
	if type(name) == "table" then
		return table.find(name, name2) ~= nil
	end
	return name == name2
end

local function getReadableName(name) -- 2 equivalent calls inferred from this helper
	if type(name) == "table" then
		return table.concat(name, " or ")
	elseif type(name) == "string" then
		return name
	end
	return "*"
end

local function validateInstancesFromSchema(
	instance,
	instance2,
	dict,
	call,
	missingErrorKey: string?,
	skipInstanceContext: boolean?
)
	dict[instance] = true
	if instance2._ignoreDescendants then
		assert(
			not instance2._children,
			"if _ignoreDescendants is true, there should be no descendants in the schema as they would be ignored anyway"
		)

		for _, descendant in instance:GetDescendants() do
			dict[descendant] = true
		end

		return
	end

	for _, child in instance2._children or {} do
		local found = false
		for _, child2 in instance:GetChildren() do
			if
				dict[child2] == nil
				and child2.ClassName == child.ClassName
				and (child.Name == nil or checkName(child.Name, child2.Name)) -- inferred equivalent call
			then
				validateInstancesFromSchema(
					child2,
					child,
					dict,
					call,
					missingErrorKey,
					skipInstanceContext
				)
				found = true
				break
			end
		end

		if not found and not child._optional then
			local instance3 = if skipInstanceContext then nil else instance
			call:fail(missingErrorKey or ErrorSourceStrings.Keys.AssetSchemaMissingItem, {
				ParentPath = instance:GetFullName(),
				ExpectedClass = child.ClassName,
				ExpectedName = getReadableName(child.Name), -- inferred equivalent call
				detail = `missing required {child.ClassName}`
					.. (if child.Name then ` named '{getReadableName(child.Name)}'` else "") -- inferred equivalent call
					.. ` inside '{instance.Name}'`,
			}, instance3)
		end
	end
end

local function validateNoInstancesOutsideSchema(
	instance,
	byDescendant,
	call,
	unauthorizedErrorKey: string?,
	skipInstanceContext: boolean?
)
	local fullNames = {}
	for _, descendant in instance:GetDescendants() do
		if byDescendant[descendant] == nil then
			table.insert(fullNames, descendant:GetFullName())
		end
	end

	if #fullNames > 0 then
		local instance2 = if skipInstanceContext then nil else instance
		call:fail(unauthorizedErrorKey or ErrorSourceStrings.Keys.AssetSchemaUnexpectedItems, {
			UnexpectedDescendantPaths = table.concat(fullNames, ", "),
			detail = `unauthorized instances found: {table.concat(fullNames, ", ")}`,
		}, instance2)
	end
end

local function validateInstanceTreeAgainstSchema(instance, instance2, call, data)
	local skipRootClassCheck = if data then data.skipRootClassCheck else nil
	local missingErrorKey = if data then data.missingErrorKey else nil
	local unauthorizedErrorKey = if data then data.unauthorizedErrorKey else nil
	local skipInstanceContext = if data then data.skipInstanceContext else nil
	local v = {}

	if not skipRootClassCheck then
		if instance2.ClassName ~= instance.ClassName then
			call:fail(ErrorSourceStrings.Keys.AssetSchemaWrongRootClass, {
				RootClass = instance.ClassName,
				ExpectedClass = instance2.ClassName,
			})
			return
		elseif instance2.Name ~= nil and not checkName(instance2.Name, instance.Name) then -- inferred equivalent call
			call:fail(ErrorSourceStrings.Keys.AssetSchemaWrongRootName, {
				RootName = instance.Name,
				ExpectedName = instance2.Name,
			})
			return
		end
	end

	validateInstancesFromSchema(instance, instance2, v, call, missingErrorKey, skipInstanceContext)
	validateNoInstancesOutsideSchema(instance, v, call, unauthorizedErrorKey, skipInstanceContext)
end

return validateInstanceTreeAgainstSchema