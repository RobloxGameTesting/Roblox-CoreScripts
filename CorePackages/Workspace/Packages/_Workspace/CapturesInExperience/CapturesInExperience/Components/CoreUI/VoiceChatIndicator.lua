local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local default = require(parent.VoiceChatCore).CoreVoiceManager.default
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)

local ControlState = Foundation.Enums.ControlState
local Icon = Foundation.Icon
local Popover = Foundation.Popover
local PopoverAlign = Foundation.Enums.PopoverAlign
local Text = Foundation.Text
local View = Foundation.View

local useLocalization = Localization.Hooks.useLocalization
local useScaledValue = Foundation.Hooks.useScaledValue
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useTokens = Foundation.Hooks.useTokens

local CaptureTriggerType = require(Package.Enums.CaptureTriggerType)
local Constants = require(Package.Constants)

local function VoiceChatIndicator(p)
	local localization = useLocalization({
		voiceChatMutedLabel = "Feature.Captures.Label.VideoCaptureVoiceChatMutedTooltip",
		voiceChatMutedTitle = "Feature.Captures.Title.VideoCaptureVoiceChatMutedTooltip",
	})
	local scaledValue = useScaledValue(320)
	local tokens = useTokens()

	local isOpen, setIsOpen = React.useState(false)

	local result = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].IsVideoCaptureActive.triggerType
	end)

	local onStateChanged = React.useCallback(function(p)
		if p == ControlState.Pressed then
			setIsOpen(not isOpen)
		end
	end, { isOpen })

	local onPressedOutside = React.useCallback(function()
		setIsOpen(false)
	end, {})

	if not default:UserVoiceEnabled() or not default:IsInitialized() then
		return nil
	end

	if result ~= CaptureTriggerType.UserCapture and result ~= CaptureTriggerType.DeveloperCapture then
		return nil
	end

	if game:GetEngineFeature("ReenableMomentsVoice") then
		return nil
	end

	return React.createElement(View, {
		LayoutOrder = p.layoutOrder,
		onStateChanged = onStateChanged,
		tag = "anchor-center-center clip position-center-center radius-circle size-700-700",
	}, {
		Popover = React.createElement(Popover.Root, { isOpen = isOpen }, {
			Anchor = React.createElement(Popover.Anchor, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
			}, {
				DeafenIcon = React.createElement(Icon, {
					name = "icons/controls/headphoneDeafen_small",
					size = Foundation.Enums.IconSize.Small,
					style = tokens.Color.Content.Emphasis,
				}),
			}),
			Content = React.createElement(Popover.Content, {
				align = PopoverAlign.Center,
				hasArrow = false,
				onPressedOutside = onPressedOutside,
				side = {
					offset = tokens.Size.Size_500,
					position = p.popoverSide,
				},
			}, {
				Tooltip = React.createElement(View, {
					sizeConstraint = {
						MaxSize = Vector2.new(scaledValue, math.huge),
					},
					tag = "auto-xy col gap-xsmall padding-y-small padding-x-medium",
				}, {
					Title = React.createElement(Text, {
						tag = "size-full-0 auto-y text-truncate-end text-align-x-left text-title-small",
						Text = localization.voiceChatMutedTitle,
					}),
					Subtitle = React.createElement(Text, {
						tag = "size-full-0 auto-y text-wrap text-align-x-left text-body-small",
						Text = localization.voiceChatMutedLabel,
					}),
				}),
			}),
		}),
	})
end

return VoiceChatIndicator