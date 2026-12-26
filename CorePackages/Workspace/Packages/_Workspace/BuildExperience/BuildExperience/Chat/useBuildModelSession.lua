local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local GetBuildModelSelectionStore = require(BuildExperience.Stores.GetBuildModelSelectionStore)
local createBuildModelSelectionStore = require(BuildExperience.Stores.GetBuildModelSelectionStore.createBuildModelSelectionStore)

local function useBuildModelSession(p: number?, p2: string?, p3)
	local buildModelSelectionStore = GetBuildModelSelectionStore(false)
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p4)
			if p ~= nil and p > 0 then
				return buildModelSelectionStore.getUniverse(p, p4)
			end
			return if p2 ~= nil then buildModelSelectionStore.getDraft(p2, p4) else nil
		end)
	end, { buildModelSelectionStore, p, p2 })
	local entry = SignalsReact.useSignalState(computed)
	local computed2 = React.useMemo(function()
		return Signals.createComputed(function(p)
			if entry ~= nil and entry.getSelection(p) ~= nil and p3 ~= nil then
				return (p3.getModels(p))
			end
			return nil
		end)
	end, { entry, p3 })
	local models = SignalsReact.useSignalState(computed2)
	local computed3 = React.useMemo(function()
		return Signals.createComputed(function(p)
			local selection = if entry ~= nil then entry.getSelection(p) else nil
			return selection ~= nil and selection.isBusy
		end)
	end, { entry })
	local isBusy = SignalsReact.useSignalState(computed3)
	local computed4 = React.useMemo(function()
		return Signals.createComputed(function(p)
			return p3 ~= nil and p3.hasObservedModels(p)
		end)
	end, { p3 })
	local hasObservedModels = SignalsReact.useSignalState(computed4)
	React.useEffect(function()
		if entry ~= nil and models ~= nil then
			entry.restoreTier(models.current)
		end
	end, { entry, models })
	return React.useMemo(function()
		return { entry = entry, models = models, isBusy = isBusy, hasObservedModels = hasObservedModels }
	end, { entry, models, isBusy, hasObservedModels })
end

return useBuildModelSession