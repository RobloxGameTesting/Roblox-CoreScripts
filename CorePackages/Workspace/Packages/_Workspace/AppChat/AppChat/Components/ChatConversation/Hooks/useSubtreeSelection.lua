local GuiService = game:GetService("GuiService")
local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local React = require(parent.React)
local Signals = require(parent.Signals)

local function getSelectedGuiObject() -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		return GuiService.SelectedCoreObject
	end)
	if success and result ~= nil then
		return result
	end
	return GuiService.SelectedObject
end

local function getSelectionScope(ancestor, selectedGuiObject): string -- 1 equivalent call inferred from this helper
	if selectedGuiObject == nil or not selectedGuiObject:IsDescendantOf(game) then
		return "none"
	end
	if selectedGuiObject == ancestor then
		return "self"
	end
	if selectedGuiObject:IsDescendantOf(ancestor) then
		return "descendant"
	end
	return "none"
end

local function useSubtreeSelection()
	local state, setState = React.useState("none")
	local result = React.useMemo(function()
		local signal, fn = Signals.createSignal(nil)
		local function setRef(ref)
			fn(ref)
		end
		return {
			get = signal,
			set = setRef,
		}
	end, {})

	React.useEffect(function()
		local selectionChangedConnection
		local ancestryChangedConnection

		local function disconnectAncestry() -- 2 equivalent calls inferred from this helper
			if ancestryChangedConnection then
				ancestryChangedConnection:Disconnect()
				ancestryChangedConnection = nil
			end
		end

		local function disconnectAll() -- 2 equivalent calls inferred from this helper
			disconnectAncestry() -- inferred equivalent call
			if selectionChangedConnection then
				selectionChangedConnection:Disconnect()
				selectionChangedConnection = nil
			end
		end

		local effect = Signals.createEffect(function(p)
			disconnectAll() -- inferred equivalent call
			local ancestor = result.get(p)
			if not ancestor then
				setState("none")
				return
			end

			local function syncSelectionScope() -- 1 equivalent call inferred from this helper
				disconnectAncestry() -- inferred equivalent call
				local selectedGuiObject = getSelectedGuiObject() -- inferred equivalent call
				local selectionScope = getSelectionScope(ancestor, selectedGuiObject) -- inferred equivalent call
				if selectionScope ~= "none" and selectedGuiObject ~= nil then
					ancestryChangedConnection = selectedGuiObject.AncestryChanged:Connect(syncSelectionScope)
				end
				setState(selectionScope)
			end
			syncSelectionScope() -- inferred equivalent call

			selectionChangedConnection = ancestor.SelectionChanged:Connect(syncSelectionScope)
		end)

		return function()
			effect()
			disconnectAll() -- inferred equivalent call
		end
	end, { result })

	return state, result.set
end

return useSubtreeSelection