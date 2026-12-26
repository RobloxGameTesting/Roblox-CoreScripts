local Squads = script:FindFirstAncestor("Squads")
local parent = Squads.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)

local Constants = require(Squads.Common.Constants)

local Dialog = Foundation.Dialog
local AvatarSize = Foundation.Enums.AvatarSize
local ButtonVariant = Foundation.Enums.ButtonVariant
local DialogSize = Foundation.Enums.DialogSize
local Orientation = Foundation.Enums.Orientation
local useTokens = Foundation.Hooks.useTokens

local function SquadLobbyJoinDialogView(props)
	local tokens = useTokens()
	local size = if props.isWideMode then DialogSize.Medium else DialogSize.Small

	local children
	if props.gameImage then
		children = React.createElement(Dialog.HeroMedia, {
			media = props.gameImage,
			aspectRatio = 16 / 9,
			scaleType = Enum.ScaleType.Crop,
		})
	end

	local large = if size == DialogSize.Medium then tokens.Padding.XLarge else tokens.Padding.Large
	local medium = tokens.Padding.Medium
	local heroMedia
	if children and props.rating then
		heroMedia = React.createElement(
			Foundation.View,
			{ tag = "size-full-0 auto-y", LayoutOrder = 1 },
			{
				Media = React.createElement(
					Foundation.View,
					{ tag = "col size-full-0 auto-y" },
					children
				),
				Rating = React.createElement(Foundation.View, {
					tag = "anchor-bottom-right auto-xy",
					Position = UDim2.new(1, large - medium, 1, -medium),
					ZIndex = 2,
					testId = `{props.testId}--rating`,
				}, props.rating),
			}
		)
	end

	local v = {
		text = props.joinText,
		variant = ButtonVariant.Emphasis,
		onActivated = props.onJoin,
	}

	return React.createElement(
		Foundation.OverlayProvider,
		{ DisplayOrder = Constants.SQUAD_LOBBY_MODAL_DISPLAY_ORDER },
		{
			Dialog = React.createElement(Dialog.Root, {
				ref = props.dialogRef,
				size = size,
				disablePortal = props.disablePortal ~= nil and props.disablePortal,
				hasBackdrop = props.hasBackdrop == nil or props.hasBackdrop,
				onClose = props.onClose,
				testId = props.testId,
			}, {
				HeroMedia = heroMedia or children,
				Content = React.createElement(
					Dialog.Content,
					{ LayoutOrder = 2 },
					{
						Details = React.createElement(
							Foundation.View,
							{ tag = "col gap-medium size-full-0 auto-y" },
							{
								PlayerRow = React.createElement(
									Foundation.View,
									{ tag = "row align-y-center gap-medium size-full-0 auto-y", LayoutOrder = 1 },
									{
										Avatar = React.createElement(Foundation.Avatar, {
											userId = props.userId,
											size = AvatarSize.Medium,
											LayoutOrder = 1,
											testId = `{props.testId}--avatar`,
										}),
										TextColumn = React.createElement(
											Foundation.View,
											{ tag = "col shrink gap-xxsmall size-full-0 auto-y", LayoutOrder = 2 },
											{
												PlayerName = if props.playerName
													then React.createElement(Foundation.Text, {
														tag = "size-full-0 auto-y text-title-medium text-no-wrap text-align-x-left text-truncate-end content-emphasis",
														Text = props.playerName,
														LayoutOrder = 1,
														testId = `{props.testId}--player-name`,
													})
													else nil,

												PlayingRow = React.createElement(
													Foundation.View,
													{
														tag = "row align-y-center gap-xsmall size-full-0 auto-y",
														LayoutOrder = 2,
													},
													{
														IsPlaying = React.createElement(Foundation.Text, {
															tag = "auto-xy text-body-medium text-no-wrap content-default",
															Text = props.isPlayingText,
															LayoutOrder = 1,
														}),
														ExperienceName = React.createElement(Foundation.Text, {
															tag = "shrink auto-xy text-title-medium text-no-wrap text-align-x-left text-truncate-end content-emphasis",
															Text = props.experienceName,
															LayoutOrder = 2,
															testId = `{props.testId}--experience-name`,
														}),
													}
												),
											}
										),
									}
								),
							}
						),
					}
				),
				Actions = React.createElement(Dialog.Actions, {
					LayoutOrder = 3,
					orientation = Orientation.Vertical,
					actions = if props.viewProfileText and props.onViewProfile
						then {
							v,
							{
								text = props.viewProfileText,
								variant = ButtonVariant.Standard,
								onActivated = props.onViewProfile,
							},
						}
						else { v },
				}),
			}),
		}
	)
end

return SquadLobbyJoinDialogView