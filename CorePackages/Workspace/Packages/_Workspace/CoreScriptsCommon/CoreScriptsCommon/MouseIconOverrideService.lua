local UserInputService = game:GetService("UserInputService")

local list = {}

local function update() -- 2 equivalent calls inferred from this helper
	local overrideMouseIconBehaviors = list[#list]
	if overrideMouseIconBehaviors then
		UserInputService.OverrideMouseIconBehavior = overrideMouseIconBehaviors[2]
	else
		UserInputService.OverrideMouseIconBehavior = Enum.OverrideMouseIconBehavior.None
	end
end

local MouseIconOverrideService = {}

function MouseIconOverrideService.push(value: string, value2)
	assert(type(value) == "userdata" or type(value) == "string", "key")
	assert(typeof(value2) == "EnumItem", "behavior")
	assert(value2.EnumType == Enum.OverrideMouseIconBehavior, "behavior.EnumType")

	for index, item in ipairs(list) do
		if item[1] == value then
			table.remove(list, index)
			break
		end
	end

	table.insert(list, { value, value2 })
	update() -- inferred equivalent call
end
function MouseIconOverrideService.pop(value)
	assert(type(value) == "userdata" or type(value) == "string", "key")

	local index

	for i, item in ipairs(list) do
		if item[1] == value then
			index = i
			break
		end
	end

	if index then
		table.remove(list, index)
	end
	update() -- inferred equivalent call
end

return MouseIconOverrideService