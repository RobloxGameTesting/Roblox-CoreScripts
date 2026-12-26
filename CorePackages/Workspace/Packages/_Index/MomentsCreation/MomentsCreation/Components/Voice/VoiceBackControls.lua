local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)

local Icon = Foundation.Icon
local Menu = Foundation.Menu
local View = Foundation.View

local useTokens = Foundation.Hooks.useTokens
local useLocalization = Localization.Hooks.useLocalization
local useDeviceInsets = MomentsCommon.Hooks.useDeviceInsets
local useToggleState = MomentsCommon.Hooks.useToggleState

local CreationController = require(MomentsCreation.CreationController)
local useCreationController = CreationController.useCreationController
local fireAnalyticsEvent = require(MomentsCreation.Analytics.fireAnalyticsEvent)
local makeCreationEventFields = require(MomentsCreation.Analytics.makeCreationEventFields)

local EventNames = MomentsCommon.Analytics.EventNames

local function VoiceBackControls()
	local creationController = useCreationController()
	local tokens = useTokens()
	local deviceInsets = useDeviceInsets()
	local toggleState = useToggleState(false)

	local localization = useLocalization({
		discard = "Feature.Moments.Action.DiscardChange",
		keep = "Feature.Moments.Action.KeepEditing",
	})
	local items = {
		{ id = "discard", text = localization.discard },
		{ id = "keep", text = localization.keep },
	}

	local function fireContinueEditing() -- 2 equivalent calls inferred from this helper
		fireAnalyticsEvent(
			EventNames.EditingFlowVoiceContinueEditingPressed,
			makeCreationEventFields.makeVoiceEventFields()
		)
	end

	return React.createElement(View, {
		padding = {
			top = UDim.new(0, deviceInsets.top + tokens.Padding.Medium),
			left = UDim.new(0, deviceInsets.left + tokens.Padding.Medium),
		},
		tag = "position-top-left anchor-top-left auto-xy",
		ZIndex = 10,
	}, {
		DiscardMenu = React.createElement(Menu, {
			isOpen = toggleState.enabled,
			side = Foundation.Enums.PopoverSide.Bottom,
			align = Foundation.Enums.PopoverAlign.Start,
			onPressedOutside = function()
				if not toggleState.enabled then
					return
				end
				toggleState.disable()
				fireContinueEditing() -- inferred equivalent call
			end,
			onActivated = function(kind: string)
				toggleState.disable()
				if kind == "discard" then
					creationController.discardActiveTool()
				elseif kind == "keep" then
					fireContinueEditing() -- inferred equivalent call
				end
			end,
			items = items,
		}, {
			BackButton = React.createElement(View, {
				onActivated = function()
					fireAnalyticsEvent(
						EventNames.EditingFlowVoiceBackButtonPressed,
						makeCreationEventFields.makeVoiceEventFields()
					)
					local activeSession = creationController.getActiveSession(false)
					if activeSession ~= nil and activeSession.getIsDirty(false) then
						toggleState.toggle()
					else
						creationController.commitActiveTool()
					end
				end,

				stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.Background },
				tag = "auto-xy padding-small radius-circle",
			}, {
				BackIcon = React.createElement(Icon, {
					name = BuilderIcons.Icon.ChevronLargeLeft,
					size = Foundation.Enums.IconSize.Large,
					style = tokens.Color.Content.Emphasis,
				}),
			}),
		}),
	})
end

return VoiceBackControls