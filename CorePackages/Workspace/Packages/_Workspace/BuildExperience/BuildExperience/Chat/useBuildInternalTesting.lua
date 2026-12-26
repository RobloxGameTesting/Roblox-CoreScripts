local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local createBuildModelSelectionStore = require(BuildExperience.Stores.GetBuildModelSelectionStore.createBuildModelSelectionStore)
local ModelPickerTypes = require(BuildExperience.Components.ModelPicker.ModelPickerTypes)
local experimentOverride = CreatorAgentChat.experimentOverride

local object = setmetatable({}, { __mode = "k" })

local function useBuildInternalTesting(entry, session, routeSessionId: string?)
	local ref = React.useRef(nil)

	local pending = React.useMemo(function()
		local v = session or entry
		local current = ref.current
		local pending = if v ~= nil then object[v] else nil
		if
			pending == nil
			and current ~= nil
			and current.entry == entry
			and current.routeSessionId == routeSessionId
			and (current.session == nil or current.session.getCasSessionId() == nil)
		then
			pending = current.pending
		end
		if pending ~= nil then
			if v ~= nil then
				object[v] = pending
			end
			ref.current = { entry = entry, session = session, routeSessionId = routeSessionId, pending = pending }
			return pending
		end
		local pendingKey = experimentOverride.createPendingKey()
		local count = 0
		local pending2 = {
			key = pendingKey,
			retain = function()
				count += 1
				return function()
					count -= 1
					if count == 0 then
						experimentOverride.clear(pendingKey)
					end
				end
			end,
		}
		if v ~= nil then
			object[v] = pending2
		end
		ref.current = { entry = entry, session = session, routeSessionId = routeSessionId, pending = pending2 }
		return pending2
	end, { entry, session, routeSessionId })
	local ref2 = React.useRef(nil)
	local current = React.useMemo(function()
		return {}
	end, { entry, session })
	React.useLayoutEffect(function()
		ref2.current = current
		return function()
			ref2.current = nil
		end
	end, { current })
	React.useEffect(function()
		return pending.retain()
	end, { pending })

	local callback = React.useCallback(function()
		return experimentOverride.getKey(if session ~= nil then session.getCasSessionId() else nil) or pending.key
	end, { session, pending })
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			if session ~= nil then
				session.getModels(p)
			end
			return experimentOverride.getInternalSelection(callback(), p)
		end, function(a, b)
			return a.isSelected == b.isSelected
				and a.previewHash == b.previewHash
				and a.previewSpecName == b.previewSpecName
		end)
	end, { session, callback })
	local signalState = SignalsReact.useSignalState(computed)
	local function canEdit(): boolean -- 3 equivalent calls inferred from this helper
		local selection = if entry ~= nil then entry.getSelection(false) else nil
		return ref2.current == current and selection ~= nil and not selection.isBusy
	end
	local function adoptPending() -- 3 equivalent calls inferred from this helper
		if session ~= nil then
			session.setPendingExperimentKey(pending.key)
		end
	end
	React.useLayoutEffect(function()
		if session ~= nil and experimentOverride.has(pending.key) then
			session.setPendingExperimentKey(pending.key)
		end
	end, { session, pending })

	local v
	if entry ~= nil then
		v = {
			isSelected = signalState.isSelected,
			previewHash = signalState.previewHash,
			previewSpecName = signalState.previewSpecName,
			onSelect = function()
				if canEdit() then -- inferred equivalent call
					experimentOverride.selectInternal(callback(), true)
					adoptPending() -- inferred equivalent call
				end
			end,
			onSaveSpec = function(value: string?, value2)
				if canEdit() and experimentOverride.getInternalSelection(callback(), false).isSelected then -- inferred equivalent call
					experimentOverride.set(callback(), value, value2)
					experimentOverride.selectInternal(callback(), true)
					adoptPending() -- inferred equivalent call
				end
			end,
			onExit = function()
				if canEdit() and experimentOverride.getInternalSelection(callback(), false).isSelected then -- inferred equivalent call
					experimentOverride.selectInternal(callback(), false)
					adoptPending() -- inferred equivalent call
				end
			end,
		}
	end
	return v, pending.key
end

return useBuildInternalTesting