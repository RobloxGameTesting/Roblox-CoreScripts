local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local escapeRichText = require(ChatUIPrimitives.Utils.escapeRichText)
local useInExperienceLocalization = require(ChatUIPrimitives.Hooks.useInExperienceLocalization)
local PlainTextTypes = require(script.Parent.PlainTextTypes)

local signal = Signals.createSignal(nil)

local function PlainTextRephraseToggle(props)
	local tokens = Foundation.Hooks.useTokens()
	local inExperienceLocalization = useInExperienceLocalization()
	local state, setState = React.useState(false)

	local signalState = SignalsReact.useSignalState(props.getMessageId or signal)

	React.useEffect(function()
		setState(false)
	end, { signalState })

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return props.getContent(p).wasRewritten == true
		end)
	end, { props.getContent })
	local signalState2 = SignalsReact.useSignalState(computed)

	local computed2 = React.useMemo(function()
		return Signals.createComputed(function(p)
			local originalText = props.getContent(p).originalText
			if originalText == nil or originalText.text == "" then
				return nil
			end
			return originalText.text
		end)
	end, { props.getContent })
	local signalState3 = SignalsReact.useSignalState(computed2)

	local onActivated = React.useCallback(function()
		setState(function(flag: boolean)
			return not flag
		end)
	end, {})

	if not signalState2 then
		return nil
	end

	local icon
	if state then
		icon = Foundation.Enums.IconName.ChevronLargeUp
	else
		icon = Foundation.Enums.IconName.ChevronLargeDown
	end

	local hasSizeConstraint = props.sizeConstraint ~= nil
	local tag = hasSizeConstraint and "col gap-xsmall auto-xy" or "col gap-xsmall size-full-0 auto-y"
	local tag2 = hasSizeConstraint and "col gap-xxsmall auto-xy padding-small radius-medium"
		or "col gap-xxsmall size-full-0 auto-y padding-small radius-medium"
	local tag3 = hasSizeConstraint and "auto-xy text-caption-medium text-wrap text-align-x-left content-muted"
		or "size-full-0 auto-y text-caption-medium text-wrap text-align-x-left content-muted"
	return React.createElement(Foundation.View, {
		tag = tag,
		LayoutOrder = props.LayoutOrder,
		testId = "plain-text-rephrase-toggle",
	}, {
		ToggleRow = React.createElement(
			Foundation.View,
			{ tag = "row align-y-center gap-xsmall auto-xy", LayoutOrder = 1 },
			{
				Label = React.createElement(Foundation.Text, {
					tag = "auto-xy text-caption-small text-align-x-left content-muted",
					Text = `({inExperienceLocalization("CoreScripts.TextChat.ChatWindow.RephrasedLabel")})`,
					LayoutOrder = 1,
				}),
				Caret = React.createElement(Foundation.IconButton, {
					icon = icon,
					variant = Foundation.Enums.ButtonVariant.Utility,
					size = Foundation.Enums.InputSize.XSmall,
					isCircular = true,
					onActivated = onActivated,
					testId = "rephrase-caret",
					LayoutOrder = 2,
				}),
			}
		),
		Dropdown = if state
			then React.createElement(Foundation.View, {
				tag = tag2,
				backgroundStyle = {
					Color3 = tokens.Color.Common.Scrim.Color3,
					Transparency = 0.7,
				},
				testId = "rephrase-dropdown",
				LayoutOrder = 2,
			}, {
				Original = if signalState3 ~= nil
					then React.createElement(Foundation.Text, {
						tag = tag3,
						Text = `<s>{escapeRichText(signalState3)}</s>`,
						RichText = true,
						sizeConstraint = props.sizeConstraint,
						LayoutOrder = 1,
					})
					else nil,

				Explanation = React.createElement(Foundation.Text, {
					tag = tag3,
					Text = inExperienceLocalization("CoreScripts.TextChat.ChatWindow.RephrasedReason.Description"),
					sizeConstraint = props.sizeConstraint,
					LayoutOrder = 2,
				}),
			})
			else nil,
	})
end

return PlainTextRephraseToggle