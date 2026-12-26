local GuiService = game:GetService("GuiService")

local AvatarSwitcher = script:FindFirstAncestor("AvatarSwitcher")
local parent = AvatarSwitcher.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local SignalsReact = require(parent.SignalsReact)
local useSignalState = SignalsReact.useSignalState
local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)

local useUnifiedEventListenerInExperience = AvatarExperienceAnalytics.useUnifiedEventListener.useUnifiedEventListenerInExperience

local EmptyState = require(AvatarSwitcher.Components.EmptyState)
local VerticalLayout = require(AvatarSwitcher.Components.VerticalLayout)
local HorizontalLayout = require(AvatarSwitcher.Components.HorizontalLayout)
local SingleItemLayout = require(AvatarSwitcher.Components.SingleItemLayout)
local TopBar = require(AvatarSwitcher.Components.TopBar)
local OutfitsGridWithMessage = require(AvatarSwitcher.Components.OutfitsGridWithMessage)
local PreviewPanel = require(AvatarSwitcher.Components.PreviewPanel)
local RespawnDialogContainer = require(AvatarSwitcher.Components.Modals.RespawnDialogContainer)
local getAvatarSwitcherStore = require(AvatarSwitcher.Stores.getAvatarSwitcherStore)
local ExperienceAvatarSupportType = require(AvatarSwitcher.Enums.ExperienceAvatarSupportType)

local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAvatarSwitcherUiFixes = AvatarExperienceFlags.FFlagAvatarSwitcherUiFixes
local FFlagAXTimeoutAcknowledgementGating = AvatarExperienceFlags.FFlagAXTimeoutAcknowledgementGating
local FFlagAlignSideSheetWindowCloseRight = require(parent.SharedFlags).FFlagAlignSideSheetWindowCloseRight
local TimeoutBanner = AvatarExperienceCommon.Components.TimeoutBanner

local function AvatarSwitcherContainer(props)
	local tokens = useTokens()
	local signalState = useSignalState(getAvatarSwitcherStore)
	local signalState2 = useSignalState(signalState.getIsEmpty)
	local signalState3 = SignalsReact.useSignalState(signalState.getExperienceAvatarSupportType)
	local isNoSupport = signalState3 == ExperienceAvatarSupportType.NoSupport

	useUnifiedEventListenerInExperience()

	if FFlagAXTimeoutAcknowledgementGating then
		AvatarExperienceCommon.Hooks.useAvatarChangeAcknowledgementPrompt(true)
	end

	React.useEffect(function()
		task.spawn(function()
			signalState.fetchExperienceAvatarSupportType()
		end)
	end, {})

	local v = FFlagAlignSideSheetWindowCloseRight and not props.verticalLayout and not signalState2 and not isNoSupport

	local topBar = React.createElement(TopBar, {
		onClose = props.toggleWindow,
		hideClose = if FFlagAlignSideSheetWindowCloseRight then v else nil,
	})

	local headerSlot = React.createElement(
		Foundation.View,
		{ tag = "auto-y size-full-0 col gap-0" },
		{
			TopBar = topBar,
			TimeoutBanner = React.createElement(
				Foundation.View,
				{ tag = "auto-y size-full-0 bg-surface-200" },
				{
					Banner = React.createElement(TimeoutBanner, { shouldFetch = true, shouldNavigateOnClick = false }),
				}
			),
		}
	)

	local outfitsGrid = React.createElement(OutfitsGridWithMessage)
	local element = React.createElement(PreviewPanel, { compactLayout = props.verticalLayout })

	return (React.createElement("Frame", {
		Active = true,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = tokens.Color.OverMedia.OverMedia_0.Color3,
		BackgroundTransparency = if FFlagAvatarSwitcherUiFixes
			then tokens.Color.OverMedia.OverMedia_0.Transparency * GuiService.PreferredTransparency
			else tokens.Color.OverMedia.OverMedia_0.Transparency,
	}, {
		Corner = React.createElement("UICorner", {
			CornerRadius = UDim.new(0, tokens.Radius.Medium),
		}),

		Layout = if signalState2 then React.createElement(EmptyState, { headerSlot = headerSlot })
			elseif isNoSupport then React.createElement(SingleItemLayout, {
				headerSlot = headerSlot,
				contentSlot = React.createElement(
					Foundation.View,
					{ tag = "size-full-full padding-x-xlarge col gap-medium" },
					{ OutfitsGrid = outfitsGrid }
				),
			}, {})
			elseif props.verticalLayout then React.createElement(VerticalLayout, {
				headerSlot = headerSlot,
				topItemSlot = element,
				bottomItemSlot = React.createElement(
					Foundation.View,
					{ tag = "size-full-full padding-x-xlarge padding-top-xlarge" },
					{ OutfitsGrid = outfitsGrid }
				),
			})
			else React.createElement(HorizontalLayout, {
				headerSlot = headerSlot,
				onClose = if v then props.toggleWindow else nil,
				leftItemSlot = React.createElement(
					Foundation.View,
					{ tag = "size-full-full padding-x-xlarge" },
					{ OutfitsGrid = outfitsGrid }
				),
				rightItemSlot = element,
			}),

		RespawnDialogContainer = React.createElement(RespawnDialogContainer, {
			toggleWindow = props.toggleWindow,
			getRespawnBehaviour = props.getRespawnBehaviour,
			respawnBehaviorChangedEvent = props.respawnBehaviorChangedEvent,
		}),
	}))
end

return AvatarSwitcherContainer