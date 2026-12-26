local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local ExpChatShared = require(parent.ExpChatShared)
local Rodux = require(parent.Rodux)
local Dictionary = require(parent.llama).Dictionary

local Actions = ExpChat.Actions
local ChatInputBarConfigurationEnabled = require(Actions.ChatInputBarConfigurationEnabled)
local SetCoreGuiEnabledChanged = require(Actions.SetCoreGuiEnabledChanged)
local ClientAppLoaded = ExpChatShared.Actions.ClientAppLoaded
local DevTextBoxEnabledChanged = require(Actions.DevTextBoxEnabledChanged)

local FFlagExpChatFixDevTextBoxReset = require(ExpChat.Flags.FFlagExpChatFixDevTextBoxReset)

local v = {
	_propertyEnabled = true,
	_coreGuiEnabled = true,
	_devTextBoxEnabled = false,
	value = true,
}

return Rodux.createReducer(v, {
	[ChatInputBarConfigurationEnabled.name] = function(p, p2)
		local enabled
		if FFlagExpChatFixDevTextBoxReset then
			enabled = p._coreGuiEnabled and (p2.enabled or p._devTextBoxEnabled)
		else
			enabled = p._coreGuiEnabled and not p._devTextBoxEnabled and p2.enabled
		end

		return Dictionary.join(p, {
			_propertyEnabled = p2.enabled,
			value = enabled,
		})
	end,

	[SetCoreGuiEnabledChanged.name] = function(p, p2)
		local enabled
		if FFlagExpChatFixDevTextBoxReset then
			enabled = p2.enabled and (p._propertyEnabled or p._devTextBoxEnabled)
		else
			enabled = p._propertyEnabled and not p._devTextBoxEnabled and p2.enabled
		end

		return Dictionary.join(p, {
			_coreGuiEnabled = p2.enabled,
			value = enabled,
		})
	end,

	[DevTextBoxEnabledChanged.name] = function(p, p2)
		local enabled
		if FFlagExpChatFixDevTextBoxReset then
			enabled = p._coreGuiEnabled and (p._propertyEnabled or p2.enabled)
		else
			enabled = p._coreGuiEnabled and p2.enabled
		end

		return Dictionary.join(p, {
			_devTextBoxEnabled = p2.enabled,
			value = enabled,
		})
	end,

	[ClientAppLoaded.name] = function(p, p2)
		local isChatCoreGuiEnabled = (p._propertyEnabled or p._devTextBoxEnabled) and p2.isChatCoreGuiEnabled

		return Dictionary.join(p, {
			_coreGuiEnabled = p2.isChatCoreGuiEnabled,
			value = isChatCoreGuiEnabled,
		})
	end,
})