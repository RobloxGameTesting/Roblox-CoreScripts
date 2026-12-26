local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local GetBuildModelSelectionStore = require(BuildExperience.Stores.GetBuildModelSelectionStore)
local createBuildModelSelectionStore = require(BuildExperience.Stores.GetBuildModelSelectionStore.createBuildModelSelectionStore)
local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local ModelPickerTypes = require(BuildExperience.Components.ModelPicker.ModelPickerTypes)

local function useBuildModelSelection(p: number?, p2: string?, p3, p4, flag: boolean?, internalTesting)
	local buildModelSelectionStore = GetBuildModelSelectionStore(false)
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p5)
			if p3 ~= nil then
				return nil
			end
			if p ~= nil and p > 0 then
				return buildModelSelectionStore.getUniverse(p, p5)
			end
			return if p2 ~= nil then buildModelSelectionStore.getDraft(p2, p5) else nil
		end)
	end, { buildModelSelectionStore, p, p2, p3 })
	local signalState = SignalsReact.useSignalState(computed)
	local computed2 = React.useMemo(function()
		return Signals.createComputed(function(p)
			return if signalState ~= nil then signalState.getSelection(p) else nil
		end)
	end, { signalState })
	local signalState2 = SignalsReact.useSignalState(computed2)
	local onSelect = React.useCallback(function(kind: string)
		if
			signalState ~= nil
			and (kind == "default" or kind == "advanced")
			and signalState.selectTier(kind)
			and internalTesting ~= nil
			and internalTesting.onExit ~= nil
		then
			internalTesting.onExit()
		end
	end, { signalState, internalTesting })

	local data = React.useMemo(function()
		local options = {}
		for _, id in { "default", "advanced" } do
			local option = {
				id = id,
				model = id == "default" and "Default" or "Advanced",
				isAvailable = p4 == nil and (id == "default" or flag ~= true),
				isAvailabilityConfirmed = p4 ~= nil or flag == true,
			}
			if p4 ~= nil then
				for _, v in p4.available do
					if v.id == id then
						option.isAvailable = true
						option.rateMultiplier = v.rateMultiplier
					end
				end
			end
			table.insert(options, option)
		end
		return { options = options }
	end, { p4, flag })

	return React.useMemo(function()
		if p3 ~= nil then
			return p3
		end
		if signalState2 == nil then
			return nil
		end
		return {
			internalTesting = internalTesting,
			data = data,
			selectedId = signalState2.intendedTier,
			isDisabled = signalState2.isBusy,
			onSelect = onSelect,
		}
	end, { p3, signalState2, onSelect, data, internalTesting })
end

return useBuildModelSelection