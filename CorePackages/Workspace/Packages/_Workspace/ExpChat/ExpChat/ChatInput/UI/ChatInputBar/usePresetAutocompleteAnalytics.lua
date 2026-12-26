local HttpService = game:GetService("HttpService")

local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local React = require(parent.React)
local ExpChatShared = require(parent.ExpChatShared)

local GetPresetChatStore = require(ExpChat.Stores.GetPresetChatStore)
local Constants = require(ExpChat.PresetChat.Constants)
local PresetSearch = require(ExpChat.Autocomplete.PresetSearch)

local getEnableChatInputBarConfigurationAutocompleteEnabled = require(ExpChat.Flags.getEnableChatInputBarConfigurationAutocompleteEnabled)

local ExtendedStandardizedFields = Constants.Analytics.ExtendedStandardizedFields

local v = {}

local function usePresetAutocompleteAnalytics(data)
	local autocompleteDropdownReducer = data.autocompleteDropdownReducer
	local v2 = if autocompleteDropdownReducer ~= nil then autocompleteDropdownReducer.results else v

	local enableChatInputBarConfigurationAutocompleteEnabled = autocompleteDropdownReducer ~= nil
		and autocompleteDropdownReducer.activated
		and autocompleteDropdownReducer.autocompleteType == "presets"
		and #v2 > 0
		and data.isFocused
		and data.autocompleteEnabled == true
		and getEnableChatInputBarConfigurationAutocompleteEnabled()

	local ref = React.useRef(nil)

	local ref2 = React.useRef({})
	local ref3 = React.useRef({})

	local ref4 = React.useRef({})
	local ref5 = React.useRef(nil)

	local callback = React.useCallback(function()
		local current = ref.current
		if current == nil then
			return
		end

		local indices = {}
		for i, key in ref4.current do
			indices[key] = i - 1
		end

		local list = {}
		for _, preset_id in ref2.current do
			local index = indices[preset_id]
			table.insert(list, {
				preset_id = preset_id,
				index = if index ~= nil then index else -1,
				click = if ref5.current == preset_id then 1 else 0,
			})
		end

		ref.current = nil
		ref2.current = {}
		ref3.current = {}
		ref4.current = {}
		ref5.current = nil

		ExpChatShared.Analytics:TelemetryLogEvent(ExpChatShared.Analytics.ExpChatPresetActionConfig, {
			event_type = Constants.Analytics.EventTypes.Dismiss,
			component = Constants.Analytics.Components.AutocompleteDropdown,
			autocomplete_session_id = current,
			preset_items = HttpService:JSONEncode(list),
		}, ExtendedStandardizedFields)
	end, {})

	local recordPresetChosen = React.useCallback(function(p: string)
		if ref.current == nil then
			return
		end
		local presetId = PresetSearch.getPresetIdForValue(GetPresetChatStore(false), p)
		if presetId == nil then
			return
		end
		ref5.current = presetId
	end, {})

	React.useEffect(function()
		if not enableChatInputBarConfigurationAutocompleteEnabled then
			return
		end

		local presetChatStore = GetPresetChatStore(false)
		local current = {}
		for _, v in v2 do
			local presetId = PresetSearch.getPresetIdForValue(presetChatStore, v)
			if presetId ~= nil then
				table.insert(current, presetId)
				if not ref3.current[presetId] then
					ref3.current[presetId] = true
					table.insert(ref2.current, presetId)
				end
			end
		end
		ref4.current = current
	end, { enableChatInputBarConfigurationAutocompleteEnabled, v2 })

	React.useEffect(function()
		if not enableChatInputBarConfigurationAutocompleteEnabled then
			callback()
			return
		end

		if ref.current ~= nil then
			return
		end

		local guid = HttpService:GenerateGUID(false)
		ref.current = guid

		ExpChatShared.Analytics:TelemetryLogEvent(ExpChatShared.Analytics.ExpChatPresetActionConfig, {
			event_type = Constants.Analytics.EventTypes.Show,
			component = Constants.Analytics.Components.AutocompleteDropdown,
			autocomplete_session_id = guid,
		}, ExtendedStandardizedFields)
	end, { enableChatInputBarConfigurationAutocompleteEnabled, callback })

	React.useEffect(function()
		return function()
			callback()
		end
	end, { callback })

	return { recordPresetChosen = recordPresetChosen }
end

return usePresetAutocompleteAnalytics