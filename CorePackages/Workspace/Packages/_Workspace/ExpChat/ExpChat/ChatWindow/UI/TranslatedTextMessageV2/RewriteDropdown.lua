local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local useSignalBinding = SignalsReact.useSignalBinding
local GetRewriteDropdownStore = require(ExpChat.Stores.GetRewriteDropdownStore)
local GetMessagesStore = require(ExpChat.Stores.GetMessagesStore)

local Localization = require(ExpChat.Localization)

local Flags = ExpChat.Flags
local FStringInExpChatRewriteReasonKey = require(Flags.FStringInExpChatRewriteReasonKey)

local mergeBindableScalar = require(ExpChat.ChatWindow.Helpers.mergeBindableScalar)

local function RewriteDropdown(props)
	local tokens = Foundation.Hooks.useTokens()

	local localization = Localization.useLocalization({
		rewrittenReasonLabelText = FStringInExpChatRewriteReasonKey,
		defaultRewrittenReasonLabelText = "CoreScripts.TextChat.ChatWindows.RewrittenReasonLabel",
	})
	local rewrittenReasonLabelText
	if localization.rewrittenReasonLabelText and localization.rewrittenReasonLabelText ~= "" then
		rewrittenReasonLabelText = localization.rewrittenReasonLabelText
	else
		rewrittenReasonLabelText = localization.defaultRewrittenReasonLabelText
	end

	local messagesStore = GetMessagesStore(false)
	local rewriteDropdownStore = GetRewriteDropdownStore(false)

	local result = React.useMemo(function()
		local computed = Signals.createComputed(function(p)
			local componentId = rewriteDropdownStore.getComponentId(p)
			if not componentId then
				return nil
			end
			local openMessageId = rewriteDropdownStore.getOpenMessageId(p)
			if not openMessageId then
				return nil
			end

			local messageComponentSignal = messagesStore.getMessageComponentSignal(componentId)
			if not messageComponentSignal then
				return nil
			end
			local result = messageComponentSignal(p)
			if not result then
				return nil
			end
			local message = messagesStore.getMessage(result)
			local result2 = message(p)
			if not result2 then
				return nil
			end
			return if result == openMessageId then result2 else nil
		end)

		local computed2 = Signals.createComputed(function(p)
			local result = computed(p)
			if not result then
				return false
			end
			return result.wasRewritten
		end)

		local computed3 = Signals.createComputed(function(p)
			local componentId = rewriteDropdownStore.getComponentId(p)
			if not componentId then
				return 0
			end
			local layoutOrderSignal = messagesStore.getLayoutOrderSignal(componentId)
			if not layoutOrderSignal then
				return 0
			end
			return layoutOrderSignal(p) + 1
		end)

		local computed4 = Signals.createComputed(function(p)
			local result = computed(p)
			if not result then
				return ""
			end
			return result.originalText or ""
		end)

		return {
			getVisible = computed2,
			getLayoutOrder = computed3,
			getOriginalText = computed4,
		}
	end, {})

	local visible = useSignalBinding(result.getVisible)
	local layoutOrder = useSignalBinding(result.getLayoutOrder)
	local text = useSignalBinding(result.getOriginalText)
	local textVisible = text:map(function(value)
		return value ~= nil and value ~= ""
	end)

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.XY,
		Size = UDim2.new(1, 0, 0, 0),
		LayoutOrder = layoutOrder,
		Visible = visible,
	}, {
		UIPadding = React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, tokens.Padding.XXSmall),
			PaddingBottom = UDim.new(0, tokens.Padding.XXSmall),
			PaddingRight = props.arButtonPadding,
		}),
		React.createElement(Foundation.View, {
			tag = "col align-x-left gap-xxsmall padding-small radius-medium size-full-0 auto-y",
			backgroundStyle = {
				Color3 = tokens.Color.Common.Scrim.Color3,
				Transparency = mergeBindableScalar(0.7, props.textTransparency),
			},
		}, {
			OriginalText = React.createElement(Foundation.Text, {
				Text = text,
				tag = "text-body-small text-align-x-left text-wrap size-full-0 auto-y",
				LayoutOrder = 1,
				RichText = true,
				Visible = textVisible,
				textStyle = {
					Color3 = tokens.Color.Content.Muted.Color3,
					Transparency = mergeBindableScalar(tokens.Color.Content.Muted.Transparency, props.textTransparency),
				},
				stroke = {
					Color = Color3.fromRGB(0, 0, 0),
					Transparency = mergeBindableScalar(0.5, props.textTransparency),
					Thickness = tokens.Stroke.Thin,
				},
			}),

			Divider = React.createElement(Foundation.Divider, {
				orientation = Foundation.Enums.Orientation.Horizontal,
				LayoutOrder = 2,
				Visible = React.joinBindings({ props.textTransparency, textVisible }):map(function(list)
					return list[1] < 1 and list[2]
				end),
				DividerVariant = Foundation.Enums.DividerVariant.Default,
			}),

			ReasoningText = React.createElement(Foundation.Text, {
				Text = rewrittenReasonLabelText,
				tag = "text-body-small text-align-x-left text-wrap size-full-0 auto-y",
				LayoutOrder = 3,
				RichText = true,
				textStyle = {
					Color3 = tokens.Color.Content.Default.Color3,
					Transparency = mergeBindableScalar(
						tokens.Color.Content.Default.Transparency,
						props.textTransparency
					),
				},
				stroke = {
					Color = Color3.fromRGB(0, 0, 0),
					Transparency = mergeBindableScalar(0.5, props.textTransparency),
					Thickness = tokens.Stroke.Thin,
				},
			}),
		}),
	})
end

return React.memo(RewriteDropdown)