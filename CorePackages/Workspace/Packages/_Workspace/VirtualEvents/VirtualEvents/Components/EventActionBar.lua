local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local React = require(VirtualEvents.Parent.React)
local Foundation = require(VirtualEvents.Parent.Foundation)
local UIBlox = require(VirtualEvents.Parent.UIBlox)
local GamePlayButton = require(VirtualEvents.Parent.GamePlayButton)
local RoactNetworking = require(VirtualEvents.Parent.RoactServiceTags).RoactNetworking
local useRoactService = require(VirtualEvents.Parent.RobloxAppHooks).useRoactService
local VirtualEventsState = require(VirtualEvents.Parent.VirtualEventsState)
local useExperienceSubtitle = require(VirtualEvents.Hooks.useExperienceSubtitle)

local View = Foundation.View
local Button = Foundation.Button
local ButtonSize = Foundation.Enums.ButtonSize
local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior
local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens

local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local usePlayButtonState = GamePlayButton.usePlayButtonState
local PlayButtonStates = GamePlayButton.PlayButtonStates

local function EventActionBar(props)
	local tokens = useTokens()
	local text = if props.universeId then useExperienceSubtitle(props.universeId) else nil

	local roactService = useRoactService(RoactNetworking)
	local playButtonState = usePlayButtonState(roactService, props.universeId or "")
	local isPlayable = playButtonState.playButtonState == PlayButtonStates.Playable
		or playButtonState.playButtonState == PlayButtonStates.PlayableWithParty

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	}, {
		Layout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 16),
		}),

		UpperContainer = React.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 40),
			BackgroundTransparency = 1,
			LayoutOrder = 1,
		}, {
			Layout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 12),
			}),

			ExperienceThumbnail = React.createElement("ImageButton", {
				Active = true,
				Size = UDim2.fromOffset(40, 40),
				BorderSizePixel = 0,
				Image = ("rbxthumb://type=GameIcon&id=%s&w=150&h=150"):format(props.universeId),
				[React.Event.Activated] = props.onExperienceTileActivated,
			}, {
				UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
			}),

			EventInfo = React.createElement("Frame", {
				Size = UDim2.new(1, -52, 1, 0),
				BackgroundTransparency = 1,
				LayoutOrder = 2,
			}, {
				Layout = React.createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					FillDirection = Enum.FillDirection.Vertical,
				}),
				ExperienceName = React.createElement(Text, {
					LayoutOrder = 1,
					Size = UDim2.fromScale(1, if text then 0.5 else 1),
					Text = props.experienceName,
					textStyle = tokens.Color.Content.Emphasis,
					fontStyle = tokens.Typography.TitleLarge,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.SplitWord,
					TextWrapped = false,
				}),
				ExperienceSubtitle = if text
					then React.createElement(Text, {
						LayoutOrder = 2,
						Size = UDim2.fromScale(1, 0.5),
						Text = text,
						textStyle = tokens.Color.Content.Default,
						fontStyle = tokens.Typography.BodyLarge,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextTruncate = Enum.TextTruncate.None,
						TextWrapped = false,
					})
					else nil,
			}),
		}),

		LowerContianer = if props.ctaProps.button
			then React.createElement(View, {
				LayoutOrder = 2,
				size = UDim2.new(1, 0, 0, 40),
				tag = {
					["row gap-small wrap auto-y size-full-0"] = true,
					["fill-x"] = true,
				},
			}, {
				CTAButton = React.createElement(Button, {
					text = props.ctaProps.button.text,
					variant = ButtonVariant[props.ctaProps.button.variant],
					onActivated = if isPlayable then props.ctaProps.button.onActivated else function() end,
					fillBehavior = FillBehavior.Fill,
					size = ButtonSize.Medium,
					isDisabled = not isPlayable,
				}),
				ShareButtonWrapper = if props.ctaProps.icon
					then React.createElement("Frame", {
						Size = UDim2.fromOffset(40, 40),
						BackgroundTransparency = 1,
					}, {
						ShareButton = React.createElement(Button, {
							variant = ButtonVariant.Standard,
							onActivated = if isPlayable then props.ctaProps.icon.onActivated else function() end,
							fillBehavior = FillBehavior.Fill,
							size = ButtonSize.Medium,
							isDisabled = not isPlayable,
						}),
						ShareIcon = React.createElement(ImageSetLabel, {
							ZIndex = 2,
							Size = UDim2.fromOffset(32, 32),
							Image = Images[props.ctaProps.icon.icon],
							BackgroundTransparency = 1,
							Position = UDim2.fromOffset(4, 4),
						}),
					})
					else nil,
			})
			else nil,
	})
end

return EventActionBar