local ExpChat = script:FindFirstAncestor("ExpChat")
local Config = require(ExpChat.Config)
local memoize = require(ExpChat.memoize)

local FFlagEnableInExpChatRewrite = require(ExpChat.Flags.FFlagEnableInExpChatRewrite)
local FFlagExpChatGlobalTabDefault = require(ExpChat.Flags.FFlagExpChatGlobalTabDefault)
local formatGlobalChatPrefix = require(ExpChat.formatGlobalChatPrefix)

local function fn(kind: string?): boolean -- 4 equivalent calls inferred from this helper
	return kind == nil or kind == ""
end

local result = memoize(function(options, dict, p)
	local state = {
		text = options.text or "",
		prefixText = if FFlagExpChatGlobalTabDefault
			then formatGlobalChatPrefix(options.prefixText or "", options, p)
			else options.prefixText or "",
		translation = options.translation or "",
		useTranslation = options.useTranslation,
		bodyTextProperties = {},
		prefixTextProperties = {},
		wasRewritten = if FFlagEnableInExpChatRewrite then options.wasRewritten or false else nil,
		originalText = if FFlagEnableInExpChatRewrite then options.originalText or "" else nil,
	}

	if dict then
		for k, _ in pairs(Config.DefaultChatWindowMessagePropertiesInstanceSettings) do
			state.bodyTextProperties[k] = dict[k]
			state.prefixTextProperties[k] = dict[k]
		end
	end

	if options.chatWindowMessageProperties then
		local chatWindowMessageProperties = options.chatWindowMessageProperties

		if fn(chatWindowMessageProperties.Text) then -- inferred equivalent call
			state.text = state.text
		else
			state.text = chatWindowMessageProperties.Text
		end
		if fn(chatWindowMessageProperties.PrefixText) then -- inferred equivalent call
			state.prefixText = state.prefixText
		else
			state.prefixText = chatWindowMessageProperties.PrefixText
		end
		if fn(chatWindowMessageProperties.Translation) then -- inferred equivalent call
			state.translation = state.translation
		else
			state.translation = chatWindowMessageProperties.Translation
		end

		for k, _ in pairs(Config.DefaultChatWindowMessagePropertiesInstanceSettings) do
			state.bodyTextProperties[k] = chatWindowMessageProperties[k]
			state.prefixTextProperties[k] = chatWindowMessageProperties[k]
		end

		if chatWindowMessageProperties.PrefixTextProperties then
			local prefixTextProperties = chatWindowMessageProperties.PrefixTextProperties

			if fn(prefixTextProperties.PrefixText) then -- inferred equivalent call
				state.prefixText = state.prefixText
			else
				state.prefixText = prefixTextProperties.PrefixText
			end

			for k, _ in pairs(Config.DefaultChatWindowMessagePropertiesInstanceSettings) do
				state.prefixTextProperties[k] = prefixTextProperties[k]
			end

			local uiGradient = prefixTextProperties:FindFirstChildOfClass("UIGradient")
			if uiGradient then
				local uiGradient2 = {}
				for k, _ in pairs(Config.DefaultChatWindowChildrenCustomizationProperties.UIGradient) do
					uiGradient2[k] = uiGradient[k]
				end
				state.prefixTextProperties.UIGradient = uiGradient2
			end
		end
	end

	return state
end)

return result