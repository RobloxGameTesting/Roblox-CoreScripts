local Types = require(script.Parent.Types)

local function readValue(instance)
	if instance:IsA("StringValue") then
		return instance.Value
	elseif instance:IsA("IntValue") or instance:IsA("NumberValue") then
		return instance.Value
	elseif instance:IsA("BoolValue") then
		return instance.Value
	elseif instance:IsA("Color3Value") then
		return instance.Value
	elseif instance:IsA("Vector3Value") then
		return instance.Value
	elseif instance:IsA("CFrameValue") then
		return instance.Value
	elseif instance:IsA("ObjectValue") then
		return instance.Value
	elseif instance:IsA("Folder") then
		local children = instance:GetChildren()

		local list = {}
		local flag = #children > 0
		for _, child in children do
			local index = tonumber(child.Name)
			if index == nil or index < 1 or index % 1 ~= 0 then
				flag = false
				break
			end
			table.insert(list, { index = index, child = child })
		end
		if flag then
			table.sort(list, function(a, b)
				return a.index < b.index
			end)
			local result = {}
			for k, item in list do
				local value = readValue(item.child)

				result[k] = value
				if value == nil then
					warn(
						`parseSceneAsset: {item.child:GetFullName()} is a {item.child.ClassName}, which holds no value this parser reads. Slot {k} is empty.`
					)
				end
			end
			return result
		end
		local result = {}
		for _, child in children do
			result[child.Name] = readValue(child)
		end
		return result
	end
	return nil
end

local function findSceneFolder(instance)
	local momentScene = instance:FindFirstChild("MomentScene")
	if momentScene ~= nil then
		return momentScene
	end
	if instance:FindFirstChild("Type") ~= nil then
		return instance
	end
	if instance:FindFirstChild("Args") ~= nil then
		return instance
	end
	for _, child in instance:GetChildren() do
		if child:FindFirstChild("Type") ~= nil or child:FindFirstChild("Args") ~= nil then
			return child
		end
	end
	return instance
end

local function parseSceneAsset(instance)
	local sceneFolder = findSceneFolder(instance)

	local value
	local kind = if sceneFolder then sceneFolder:FindFirstChild("Type") else nil
	if kind ~= nil and kind:IsA("StringValue") then
		value = kind.Value
	end

	local args = {}
	local args2 = if sceneFolder then sceneFolder:FindFirstChild("Args") else nil
	if args2 ~= nil then
		for _, child in args2:GetChildren() do
			args[child.Name] = readValue(child)
		end
	end

	return {
		type = value,
		args = args,
	}
end

return parseSceneAsset