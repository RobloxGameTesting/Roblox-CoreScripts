local Players = game:GetService("Players")
local StarterPlayer = game:GetService("StarterPlayer")

local userPlayerScriptsCCLIntegrationD = game:GetEngineFeature("UserPlayerScriptsCCLIntegrationD")

local Package = script.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local BindingConfigs = require(Package.Configs.BindingConfigs)
local ConfigTypes = require(Package.Configs.ConfigTypes)
local Constants = require(Package.Constants)

local function getStaticCharacterMovementControlCount()
	local count = 0
	for _, control in BindingConfigs.Controls do
		if
			control.keyboardInput ~= nil
			and control.keyboardInput.group.id == BindingConfigs.ControlGroups.CharacterMovement.id
		then
			count += 1
		end
	end
	return count
end

local staticCharacterMovementControlCount = getStaticCharacterMovementControlCount()

local function getAbilityLayoutOrder(name: string) -- 1 equivalent call inferred from this helper
	if string.match(name, "^AbilityAction%d+$") == nil then
		return nil
	end

	local number = tonumber(string.sub(name, 14))
	if number == nil then
		return nil
	end

	return staticCharacterMovementControlCount + number
end

local function getCharacterContext(p): Instance?
	local instance = if userPlayerScriptsCCLIntegrationD then StarterPlayer:FindFirstChild("PlayerModule") else p

	if instance == nil then
		return nil
	end

	local inputContexts = instance:FindFirstChild("InputContexts")
	if inputContexts == nil then
		return nil
	end

	local characterContext = inputContexts:FindFirstChild("CharacterContext")
	if characterContext == nil or not characterContext:IsA("InputContext") then
		return nil
	end

	return characterContext
end

local function getKeyboardCombo(inputBinding)
	local list = {}
	local primaryModifier = inputBinding.PrimaryModifier
	local secondaryModifier = inputBinding.SecondaryModifier
	local keyCode = inputBinding.KeyCode
	if primaryModifier ~= Enum.KeyCode.None then
		table.insert(list, primaryModifier)
	end
	if secondaryModifier ~= Enum.KeyCode.None then
		table.insert(list, secondaryModifier)
	end
	if keyCode ~= Enum.KeyCode.None then
		table.insert(list, keyCode)
	end

	if #list == 0 then
		return nil
	end
	return list
end

local function getAssetAttribute(inputAction, attributeName: string) -- 1 equivalent call inferred from this helper
	local attribute = inputAction:GetAttribute(attributeName)
	if type(attribute) == "string" and attribute ~= "" then
		return attribute
	end
	return nil
end

local function readAction(inputAction)
	local abilityLayoutOrder = getAbilityLayoutOrder(inputAction.Name) -- inferred equivalent call
	if abilityLayoutOrder == nil then
		return nil
	end

	local input = {}
	local input2 = {}

	for _, inputBinding in inputAction:GetChildren() do
		if not inputBinding:IsA("InputBinding") then
			continue
		end

		local keyCode = inputBinding.KeyCode
		if keyCode == nil then
			continue
		end

		if Constants.HELP_PAGE.GAMEPAD_LAYOUT_ORDER[keyCode] ~= nil then
			table.insert(input2, keyCode)
		else
			local keyboardCombo = getKeyboardCombo(inputBinding)
			if keyboardCombo ~= nil then
				table.insert(input, keyboardCombo)
			end
		end
	end

	local state = {
		label = inputAction.DisplayName,
		disabled = not inputAction.Enabled,
		actionAssetId = getAssetAttribute(inputAction, "ButtonPressedAssetId"), -- inferred equivalent call
	}
	if #input > 0 then
		state.keyboardInput = {
			input = input,
			group = BindingConfigs.ControlGroups.CharacterMovement,
			layoutOrder = abilityLayoutOrder,
		}
	end
	if #input2 > 0 then
		state.gamepadInput = { input = input2 }
	end

	return state
end

local function readAbilities(p)
	local characterContext = getCharacterContext(p)
	if characterContext == nil or not characterContext.Enabled then
		return nil
	end

	local actionsByName = {}
	for _, inputAction in characterContext:GetChildren() do
		if not inputAction:IsA("InputAction") then
			continue
		end

		local action = readAction(inputAction)
		if action ~= nil then
			actionsByName[inputAction.Name] = action
		end
	end

	return actionsByName
end

local function disconnectAll(connections) -- 10 equivalent calls inferred from this helper
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)
end

local function useAbilities(p)
	local v = p or Players.LocalPlayer
	local state, setState = React.useState(readAbilities(v))

	React.useEffect(function()
		if not userPlayerScriptsCCLIntegrationD and v == nil then
			return
		end

		local connections = {}
		local connections2 = {}
		local connections3 = {}
		local connections4 = {}
		local connections5 = {}

		local function refresh() -- 13 equivalent calls inferred from this helper
			setState(readAbilities(v))
		end

		local function fn()
			disconnectAll(connections5) -- inferred equivalent call

			local characterContext = getCharacterContext(v)
			if characterContext == nil then
				return
			end

			for _, inputAction in characterContext:GetChildren() do
				if not inputAction:IsA("InputAction") or not string.match(inputAction.Name, "^AbilityAction%d+$") then
					continue
				end

				table.insert(connections5, inputAction.Changed:Connect(refresh))
				table.insert(
					connections5,
					inputAction:GetAttributeChangedSignal("ButtonPressedAssetId"):Connect(refresh)
				)

				table.insert(
					connections5,
					inputAction.ChildAdded:Connect(function()
						fn()
						refresh() -- inferred equivalent call
					end)
				)

				table.insert(
					connections5,
					inputAction.ChildRemoved:Connect(function()
						fn()
						refresh() -- inferred equivalent call
					end)
				)

				for _, inputBinding in inputAction:GetChildren() do
					if inputBinding:IsA("InputBinding") then
						table.insert(connections5, inputBinding.Changed:Connect(refresh))
					end
				end
			end
		end

		local function fn2()
			disconnectAll(connections3) -- inferred equivalent call
			disconnectAll(connections4) -- inferred equivalent call
			disconnectAll(connections5) -- inferred equivalent call

			local instance
			if userPlayerScriptsCCLIntegrationD then
				instance = StarterPlayer:FindFirstChild("PlayerModule")
			else
				instance = v
			end

			local inputContexts = if instance then instance:FindFirstChild("InputContexts") else nil

			if inputContexts == nil then
				return
			end

			table.insert(
				connections3,
				inputContexts.ChildAdded:Connect(function()
					fn2()
					refresh() -- inferred equivalent call
				end)
			)

			table.insert(
				connections3,
				inputContexts.ChildRemoved:Connect(function()
					fn2()
					refresh() -- inferred equivalent call
				end)
			)

			local characterContext = getCharacterContext(v)
			if characterContext == nil then
				return
			end

			table.insert(connections4, characterContext.Changed:Connect(refresh))
			table.insert(
				connections4,
				characterContext.ChildAdded:Connect(function()
					fn()
					refresh() -- inferred equivalent call
				end)
			)

			table.insert(
				connections4,
				characterContext.ChildRemoved:Connect(function()
					fn()
					refresh() -- inferred equivalent call
				end)
			)

			fn()
		end

		local function fn3()
			disconnectAll(connections2) -- inferred equivalent call
			fn2()

			local playerModule = StarterPlayer:FindFirstChild("PlayerModule")
			if playerModule == nil then
				return
			end

			table.insert(
				connections2,
				playerModule.ChildAdded:Connect(function(child)
					if child.Name == "InputContexts" then
						fn2()
						refresh() -- inferred equivalent call
					end
				end)
			)

			table.insert(
				connections2,
				playerModule.ChildRemoved:Connect(function(child)
					if child.Name == "InputContexts" then
						fn2()
						refresh() -- inferred equivalent call
					end
				end)
			)
		end

		if userPlayerScriptsCCLIntegrationD then
			table.insert(
				connections,
				StarterPlayer.ChildAdded:Connect(function(child)
					if child.Name == "PlayerModule" then
						fn3()
						refresh() -- inferred equivalent call
					end
				end)
			)

			table.insert(
				connections,
				StarterPlayer.ChildRemoved:Connect(function(child)
					if child.Name == "PlayerModule" then
						fn3()
						refresh() -- inferred equivalent call
					end
				end)
			)

			fn3()
		elseif v ~= nil then
			table.insert(
				connections,
				v.ChildAdded:Connect(function(child)
					if child.Name == "InputContexts" then
						fn2()
						refresh() -- inferred equivalent call
					end
				end)
			)

			table.insert(
				connections,
				v.ChildRemoved:Connect(function(child)
					if child.Name == "InputContexts" then
						fn2()
						refresh() -- inferred equivalent call
					end
				end)
			)

			fn2()
		end
		refresh() -- inferred equivalent call

		return function()
			disconnectAll(connections) -- inferred equivalent call
			disconnectAll(connections2) -- inferred equivalent call
			disconnectAll(connections3) -- inferred equivalent call
			disconnectAll(connections4) -- inferred equivalent call
			disconnectAll(connections5) -- inferred equivalent call
		end
	end, { v })

	return state
end

return useAbilities