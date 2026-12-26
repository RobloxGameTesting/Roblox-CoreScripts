local EditProfile = script:FindFirstAncestor("EditProfile")
local parent = EditProfile.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local useStyle = UIBlox.Core.Style.useStyle
local EditSocialNetworksItem = require(EditProfile.Components.EditSocialNetworksItem)
local DropdownMenu = UIBlox.App.Menu.DropdownMenu
local VerticalScrollView = UIBlox.App.Container.VerticalScrollView
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization
local TextKeys = require(EditProfile.Common.TextKeys)
local useScreenSize = require(parent.RobloxAppHooks).useScreenSize
local RobloxAppNavigation = require(parent.RobloxAppNavigation)
local useNavigationProps = RobloxAppNavigation.useNavigationProps
local Constants = require(EditProfile.Common.Constants)
local Types = require(EditProfile.Common.Types)
local SocialNetworksInEditProfileIXP = require(EditProfile.Flags.SocialNetworksInEditProfileIXP)
local FFlagEditProfileFixFocusNavigation = require(EditProfile.Flags.FFlagEditProfileFixFocusNavigation)
local FocusNavigatorWrapper = require(EditProfile.Utils.FocusNavigatorWrapper)

local function EditSocialLinksModal(props)
	local initialText, setInitialText = React.useState(props.socialNetworks.facebook)
	local initialText2, setInitialText2 = React.useState(props.socialNetworks.twitter)
	local initialText3, setInitialText3 = React.useState(props.socialNetworks.youtube)
	local initialText4, setInitialText4 = React.useState(props.socialNetworks.twitch)
	local initialText5, setInitialText5 = React.useState(props.socialNetworks.guilded)
	local defaultKey, setDefaultKey = React.useState(props.socialNetworksVisbility)
	local keyboardOffset, setKeyboardOffset = React.useState(0)
	local isNoOne = defaultKey == Constants.VisibilitySettings.NoOne
	local localization = useLocalization({
		cancelButtonText = TextKeys.CancelButtonText,
		saveButtonText = TextKeys.SaveButtonText,
		socialNetworks = TextKeys.SocialNetworks,
		Facebook = TextKeys.Facebook,
		X = TextKeys.X,
		YouTube = TextKeys.YouTube,
		Twitch = TextKeys.Twitch,
		Guilded = TextKeys.Guilded,
		FacebookExample = TextKeys.FacebookExample,
		TwitterExample = TextKeys.TwitterExample,
		YouTubeExample = TextKeys.YouTubeExample,
		TwitchExample = TextKeys.TwitchExample,
		GuildedExample = TextKeys.GuildedExample,
		AllUsers = TextKeys.AllUsersDropDown,
		Friends = TextKeys.FriendsDropDown,
		NoOne = TextKeys.NoOneDropDown,
		FriendsFollowingAndFollowers = TextKeys.FriendsFollowingAndFollowersDropDown,
		FriendsAndFollowing = TextKeys.FriendsAndFollowingDropDown,
		VisibleTo = TextKeys.VisibleTo,
	})
	local navigationProps = useNavigationProps(function(_, p)
		return { focusOn = p.focusOn }
	end)

	local getExperimentVariant = SocialNetworksInEditProfileIXP.useGetExperimentVariant({ isExposureEnabled = true })

	local style = useStyle()
	local font = style.Font
	local theme = style.Theme
	local textSize = font.BaseSize * font.Body.RelativeSize
	local screenSize = useScreenSize()

	local function onSave()
		props.saveOnActivated(defaultKey, initialText, initialText2, initialText3, initialText4, initialText5)
	end

	local onChange = React.useCallback(function(p)
		setDefaultKey(p)
	end, {})

	if FFlagEditProfileFixFocusNavigation then
		return FocusNavigatorWrapper({ onClose = props.cancelOnActivated }, {
			React.createElement(VerticalScrollView, {
				useAutomaticCanvasSize = true,
				canvasSizeY = UDim.new(),
				elasticBehavior = Enum.ElasticBehavior.Never,
			}, {
				React.createElement(InteractiveAlert, {
					title = localization.socialNetworks,
					screenSize = screenSize,
					anchorPoint = Vector2.new(0.5, 0),
					position = UDim2.new(0.5, 0, 0, 30 + keyboardOffset),
					middleContent = function()
						return React.createElement("Frame", {
							BackgroundTransparency = 1,
							AutomaticSize = Enum.AutomaticSize.XY,
						}, {
							UIListLayout = React.createElement("UIListLayout", {
								FillDirection = Enum.FillDirection.Vertical,
								VerticalAlignment = Enum.VerticalAlignment.Center,
								HorizontalAlignment = Enum.HorizontalAlignment.Left,
								SortOrder = Enum.SortOrder.LayoutOrder,
							}),

							Facebook = React.createElement(EditSocialNetworksItem, {
								textChanged = setInitialText,
								networkTitle = localization.Facebook,
								initialText = initialText,
								placeholderText = localization.FacebookExample,
								layoutOrder = if getExperimentVariant == SocialNetworksInEditProfileIXP.Variants.VisibilityLast
									then 1
									else 2,

								focusOn = navigationProps.focusOn == 1,
								isVisibilityNoOne = isNoOne,
								setKeyboardOffset = setKeyboardOffset,
							}),

							Twitter = React.createElement(EditSocialNetworksItem, {
								textChanged = setInitialText2,
								networkTitle = localization.X,
								initialText = initialText2,
								placeholderText = localization.TwitterExample,
								layoutOrder = if getExperimentVariant == SocialNetworksInEditProfileIXP.Variants.VisibilityLast
									then 2
									else 3,

								focusOn = navigationProps.focusOn == 2,
								isVisibilityNoOne = isNoOne,
								setKeyboardOffset = setKeyboardOffset,
							}),

							YouTube = React.createElement(EditSocialNetworksItem, {
								textChanged = setInitialText3,
								networkTitle = localization.YouTube,
								initialText = initialText3,
								placeholderText = localization.YouTubeExample,
								layoutOrder = if getExperimentVariant == SocialNetworksInEditProfileIXP.Variants.VisibilityLast
									then 3
									else 4,

								focusOn = navigationProps.focusOn == 3,
								isVisibilityNoOne = isNoOne,
								setKeyboardOffset = setKeyboardOffset,
							}),

							Twitch = React.createElement(EditSocialNetworksItem, {
								textChanged = setInitialText4,
								networkTitle = localization.Twitch,
								initialText = initialText4,
								placeholderText = localization.TwitchExample,
								layoutOrder = if getExperimentVariant == SocialNetworksInEditProfileIXP.Variants.VisibilityLast
									then 4
									else 5,

								focusOn = navigationProps.focusOn == 4,
								isVisibilityNoOne = isNoOne,
								setKeyboardOffset = setKeyboardOffset,
							}),

							Guilded = React.createElement(EditSocialNetworksItem, {
								textChanged = setInitialText5,
								networkTitle = localization.Guilded,
								initialText = initialText5,
								placeholderText = localization.GuildedExample,
								layoutOrder = if getExperimentVariant == SocialNetworksInEditProfileIXP.Variants.VisibilityLast
									then 5
									else 6,

								focusOn = navigationProps.focusOn == 5,
								isVisibilityNoOne = isNoOne,
								setKeyboardOffset = setKeyboardOffset,
							}),

							Visibility = React.createElement(
								"Frame",
								{
									BackgroundTransparency = 1,
									Size = UDim2.new(1, 0, 0, 0),
									AutomaticSize = Enum.AutomaticSize.Y,
									LayoutOrder = if getExperimentVariant == SocialNetworksInEditProfileIXP.Variants.VisibilityLast
										then 6
										else 1,
									ZIndex = 2,
								},
								{
									UIListLayout = React.createElement("UIListLayout", {
										FillDirection = Enum.FillDirection.Vertical,
										SortOrder = Enum.SortOrder.LayoutOrder,
										Padding = UDim.new(0, 12),
									}),

									NetworkLabel = React.createElement("TextLabel", {
										LayoutOrder = -1,
										BackgroundTransparency = 1,
										FontFace = normalizeFontFace(style.Tokens.Typography.BodyLarge.Font),
										Text = localization.VisibleTo,
										TextSize = textSize,
										TextColor3 = theme.TextDefault.Color,
										AutomaticSize = Enum.AutomaticSize.XY,
										RichText = true,
										ZIndex = 0,
									}),

									Dropdown = React.createElement(DropdownMenu, {
										placeholder = localization[defaultKey],
										onChange = onChange,
										screenSize = Vector2.new(
											math.clamp(screenSize.X - 48, 272, 400) - 48,
											640
										),
										height = UDim.new(0, textSize + 20),
										dropdownMenuListPositionFixed = true,
										cellDatas = {
											{
												text = localization.AllUsers,
												key = Constants.VisibilitySettings.AllUsers,
											},
											{
												text = localization.FriendsFollowingAndFollowers,
												key = Constants.VisibilitySettings.FriendsFollowingAndFollowers,
											},
											{
												text = localization.FriendsAndFollowing,
												key = Constants.VisibilitySettings.FriendsAndFollowing,
											},
											{
												text = localization.Friends,
												key = Constants.VisibilitySettings.Friends,
											},
											{
												text = localization.NoOne,
												key = Constants.VisibilitySettings.NoOne,
											},
										},
										showDropShadow = true,
										defaultKey = defaultKey,
									}),
								}
							),
						})
					end,

					buttonStackInfo = {
						buttons = {
							{
								buttonType = ButtonType.Secondary,
								props = {
									onActivated = props.cancelOnActivated,
									text = localization.cancelButtonText,
								},
							},
							{
								buttonType = ButtonType.PrimarySystem,
								props = {
									onActivated = onSave,
									text = localization.saveButtonText,
								},
							},
						},
						buttonHeight = 48,
						marginBetween = 6,
						forcedFillDirection = Enum.FillDirection.Horizontal,
					},
				}),
			}),
		})
	end
	return React.createElement(VerticalScrollView, {
		useAutomaticCanvasSize = true,
		canvasSizeY = UDim.new(),
		elasticBehavior = Enum.ElasticBehavior.Never,
	}, {
		React.createElement(InteractiveAlert, {
			title = localization.socialNetworks,
			screenSize = screenSize,
			anchorPoint = Vector2.new(0.5, 0),
			position = UDim2.new(0.5, 0, 0, 30 + keyboardOffset),
			middleContent = function()
				return React.createElement("Frame", {
					BackgroundTransparency = 1,
					AutomaticSize = Enum.AutomaticSize.XY,
				}, {
					UIListLayout = React.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Vertical,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						HorizontalAlignment = Enum.HorizontalAlignment.Left,
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),

					Facebook = React.createElement(EditSocialNetworksItem, {
						textChanged = setInitialText,
						networkTitle = localization.Facebook,
						initialText = initialText,
						placeholderText = localization.FacebookExample,
						layoutOrder = if getExperimentVariant == SocialNetworksInEditProfileIXP.Variants.VisibilityLast
							then 1
							else 2,

						focusOn = navigationProps.focusOn == 1,
						isVisibilityNoOne = isNoOne,
						setKeyboardOffset = setKeyboardOffset,
					}),

					Twitter = React.createElement(EditSocialNetworksItem, {
						textChanged = setInitialText2,
						networkTitle = localization.X,
						initialText = initialText2,
						placeholderText = localization.TwitterExample,
						layoutOrder = if getExperimentVariant == SocialNetworksInEditProfileIXP.Variants.VisibilityLast
							then 2
							else 3,

						focusOn = navigationProps.focusOn == 2,
						isVisibilityNoOne = isNoOne,
						setKeyboardOffset = setKeyboardOffset,
					}),

					YouTube = React.createElement(EditSocialNetworksItem, {
						textChanged = setInitialText3,
						networkTitle = localization.YouTube,
						initialText = initialText3,
						placeholderText = localization.YouTubeExample,
						layoutOrder = if getExperimentVariant == SocialNetworksInEditProfileIXP.Variants.VisibilityLast
							then 3
							else 4,

						focusOn = navigationProps.focusOn == 3,
						isVisibilityNoOne = isNoOne,
						setKeyboardOffset = setKeyboardOffset,
					}),

					Twitch = React.createElement(EditSocialNetworksItem, {
						textChanged = setInitialText4,
						networkTitle = localization.Twitch,
						initialText = initialText4,
						placeholderText = localization.TwitchExample,
						layoutOrder = if getExperimentVariant == SocialNetworksInEditProfileIXP.Variants.VisibilityLast
							then 4
							else 5,

						focusOn = navigationProps.focusOn == 4,
						isVisibilityNoOne = isNoOne,
						setKeyboardOffset = setKeyboardOffset,
					}),

					Guilded = React.createElement(EditSocialNetworksItem, {
						textChanged = setInitialText5,
						networkTitle = localization.Guilded,
						initialText = initialText5,
						placeholderText = localization.GuildedExample,
						layoutOrder = if getExperimentVariant == SocialNetworksInEditProfileIXP.Variants.VisibilityLast
							then 5
							else 6,

						focusOn = navigationProps.focusOn == 5,
						isVisibilityNoOne = isNoOne,
						setKeyboardOffset = setKeyboardOffset,
					}),

					Visibility = React.createElement(
						"Frame",
						{
							BackgroundTransparency = 1,
							Size = UDim2.new(1, 0, 0, 0),
							AutomaticSize = Enum.AutomaticSize.Y,
							LayoutOrder = if getExperimentVariant == SocialNetworksInEditProfileIXP.Variants.VisibilityLast
								then 6
								else 1,
							ZIndex = 2,
						},
						{
							UIListLayout = React.createElement("UIListLayout", {
								FillDirection = Enum.FillDirection.Vertical,
								SortOrder = Enum.SortOrder.LayoutOrder,
								Padding = UDim.new(0, 12),
							}),

							NetworkLabel = React.createElement("TextLabel", {
								LayoutOrder = -1,
								BackgroundTransparency = 1,
								FontFace = normalizeFontFace(style.Tokens.Typography.BodyLarge.Font),
								Text = localization.VisibleTo,
								TextSize = textSize,
								TextColor3 = theme.TextDefault.Color,
								AutomaticSize = Enum.AutomaticSize.XY,
								RichText = true,
								ZIndex = 0,
							}),

							Dropdown = React.createElement(DropdownMenu, {
								placeholder = localization[defaultKey],
								onChange = onChange,
								screenSize = Vector2.new(
									math.clamp(screenSize.X - 48, 272, 400) - 48,
									640
								),
								height = UDim.new(0, textSize + 20),
								dropdownMenuListPositionFixed = true,
								cellDatas = {
									{
										text = localization.AllUsers,
										key = Constants.VisibilitySettings.AllUsers,
									},
									{
										text = localization.FriendsFollowingAndFollowers,
										key = Constants.VisibilitySettings.FriendsFollowingAndFollowers,
									},
									{
										text = localization.FriendsAndFollowing,
										key = Constants.VisibilitySettings.FriendsAndFollowing,
									},
									{
										text = localization.Friends,
										key = Constants.VisibilitySettings.Friends,
									},
									{
										text = localization.NoOne,
										key = Constants.VisibilitySettings.NoOne,
									},
								},
								showDropShadow = true,
								defaultKey = defaultKey,
							}),
						}
					),
				})
			end,

			buttonStackInfo = {
				buttons = {
					{
						buttonType = ButtonType.Secondary,
						props = {
							onActivated = props.cancelOnActivated,
							text = localization.cancelButtonText,
						},
					},
					{
						buttonType = ButtonType.PrimarySystem,
						props = {
							onActivated = onSave,
							text = localization.saveButtonText,
						},
					},
				},
				buttonHeight = 48,
				marginBetween = 6,
				forcedFillDirection = Enum.FillDirection.Horizontal,
			},
		}),
	})
end

return EditSocialLinksModal