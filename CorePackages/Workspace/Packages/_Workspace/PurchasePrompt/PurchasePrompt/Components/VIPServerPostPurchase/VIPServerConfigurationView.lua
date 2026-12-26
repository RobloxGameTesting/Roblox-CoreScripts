local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent

local React = require(parent.React)
local getFirstFocusableDescendant = require(parent.FocusNavigationUtils).getFirstFocusableDescendant
local Foundation = require(parent.Foundation)
local View = Foundation.View
local Text = Foundation.Text
local Avatar = Foundation.Avatar
local Icon = Foundation.Icon
local Button = Foundation.Button
local TextInput = Foundation.TextInput
local SearchInput = Foundation.SearchInput
local Toggle = Foundation.Toggle
local Chip = Foundation.Chip
local Menu = Foundation.Menu
local ScrollView = Foundation.ScrollView
local useTokens = Foundation.Hooks.useTokens
local Sheet = Foundation.Sheet
local AvatarSize = Foundation.Enums.AvatarSize
local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local InputFocusBehavior = Foundation.Enums.InputFocusBehavior
local InputSize = Foundation.Enums.InputSize

local snapPoints = { 0.5, 0.9 }

local function renderPlayerRow(props, player, layoutOrder: number)
	return React.createElement(View, {
		tag = "row align-y-center gap-medium size-full-0 auto-y",
		LayoutOrder = layoutOrder,
	}, {
		Avatar = React.createElement(Avatar, {
			userId = player.userId,
			size = AvatarSize.Small,
			LayoutOrder = 1,
		}),
		Name = React.createElement(Text, {
			Text = player.displayName,
			tag = "fill auto-xy text-body-medium text-align-x-left text-truncate-end content-default",
			LayoutOrder = 2,
		}),
		AddButton = React.createElement(Button, {
			testId = `--purchase-prompt-button-add-player-{player.userId}`,
			text = props.locales.add,
			icon = if player.isAdded then IconName.Check else IconName.PlusLarge,
			variant = if player.isAdded then ButtonVariant.SoftEmphasis else ButtonVariant.Standard,
			size = InputSize.Small,
			onActivated = player.onToggleAdded,
			LayoutOrder = 3,
		}),
	})
end

local function renderPlayerList(props)
	local playerRows = {}
	for k, player in props.players do
		playerRows[`Player{player.userId}`] = renderPlayerRow(props, player, k)
	end
	if #props.players == 0 then
		playerRows.Empty = React.createElement(Text, {
			Text = props.locales.noOne,
			tag = "auto-xy text-body-medium text-align-x-left content-muted",
		})
	end

	playerRows.MaxHeight = React.createElement("UISizeConstraint", {
		MaxSize = Vector2.new(math.huge, 180),
	})

	return playerRows
end

local function renderAddedPlayerChips(props)
	if #props.addedPlayers == 0 then
		return nil
	end

	local children = {}
	for layoutOrder, addedPlayer in props.addedPlayers do
		children[`Added{addedPlayer.userId}`] = React.createElement(Chip, {
			testId = `--purchase-prompt-chip-added-player-{addedPlayer.userId}`,
			text = addedPlayer.displayName,
			leading = {
				type = "AvatarGroup",
				props = { avatars = { addedPlayer.userId } },
			},
			trailing = IconName.X,
			onActivated = addedPlayer.onRemove,
			LayoutOrder = layoutOrder,
		})
	end
	return React.createElement(
		View,
		{ tag = "row wrap gap-small size-full-0 auto-y", LayoutOrder = 3 },
		children
	)
end

local function PeopleSearch(props)
	local viewProps = props.viewProps
	local ref = React.useRef(nil)
	local state, setState = React.useState(0)
	local state2, setState2 = React.useState(nil)

	local searchResults = viewProps.searchResults

	local items = React.useMemo(function()
		local result = {}
		for k, searchResult in searchResults do
			table.insert(result, {
				id = searchResult.userId,
				text = searchResult.displayName,
				leading = { type = "Avatar", userId = searchResult.userId },
				ref = if k == 1 then setState2 else nil,
			})
		end

		return result
	end, { searchResults })

	local onActivated = React.useCallback(function(userId)
		for _, searchResult in searchResults do
			if searchResult.userId == userId then
				searchResult.onSelected()
				return
			end
		end
	end, { searchResults })

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize.X)
	end, {})

	React.useEffect(function()
		local firstFocusableDescendant = if ref.current then getFirstFocusableDescendant(ref.current) else nil
		local nextSelectionDown = state2
		if firstFocusableDescendant == nil or nextSelectionDown == nil then
			return nil
		end
		firstFocusableDescendant.NextSelectionDown = nextSelectionDown
		nextSelectionDown.NextSelectionUp = firstFocusableDescendant
		return function()
			firstFocusableDescendant.NextSelectionDown = nil
			nextSelectionDown.NextSelectionUp = nil
		end
	end, { state2 })

	return React.createElement(View, {
		tag = "size-full-0 auto-y",
		ref = ref,
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		LayoutOrder = props.LayoutOrder,
	}, {
		Search = React.createElement(SearchInput, {
			testId = "--purchase-prompt-searchinput-people",
			text = viewProps.searchText,
			placeholder = viewProps.locales.searchPeople,
			onChanged = viewProps.onSearchTextChanged,
			width = UDim.new(1, 0),
		}),
		Results = React.createElement(Menu, {
			testId = "--purchase-prompt-menu-search-results",
			isOpen = viewProps.isSearchMenuOpen,
			items = items,
			anchorRef = ref,
			width = UDim.new(0, state),
			maxHeight = 240,
			onPressedOutside = viewProps.onSearchMenuDismissed,
			onActivated = onActivated,
		}),
	})
end

local function renderPrivateServerLink(props)
	local createElement = React.createElement
	local props2 = {
		tag = "col gap-small size-full-0 auto-y",
		LayoutOrder = 4,
	}
	local header = React.createElement(
		View,
		{ tag = "row align-y-center gap-medium size-full-0 auto-y", LayoutOrder = 1 },
		{
			Text = React.createElement(
				View,
				{ tag = "col fill gap-xsmall auto-y", LayoutOrder = 1 },
				{
					Heading = React.createElement(Text, {
						Text = props.locales.privateServerLink,
						tag = "auto-xy text-title-large content-emphasis",
						LayoutOrder = 1,
					}),
					Description = React.createElement(Text, {
						Text = props.locales.anyoneWithThisLinkCanJoin,
						tag = "auto-xy text-body-small content-muted",
						LayoutOrder = 2,
					}),
				}
			),
			Generate = if props.link == nil
				then React.createElement(Button, {
					testId = "--purchase-prompt-button-generate-link",
					text = props.locales.generate,
					variant = ButtonVariant.Standard,
					size = InputSize.Small,
					isLoading = props.isGeneratingLink,
					onActivated = props.onGenerateLink,
					LayoutOrder = 2,
				})
				else nil,
		}
	)

	local reactCreateElement = React.createElement

	local linkText = props.linkText
	local generateLinkPlaceholder = props.locales.generateLinkPlaceholder
	local onLinkTextChanged = props.onLinkTextChanged
	local isDisabled = props.link == nil
	local highlight = InputFocusBehavior.Highlight
	local iconTrailing

	if props.link then
		iconTrailing = {
			name = if props.isLinkCopied then IconName.Check else IconName.TwoStackedSquares,
			onActivated = props.onCopyLink,
		}
	else
		iconTrailing = nil
	end

	local props3 = {
		testId = "--purchase-prompt-textinput-link",
		label = "",
		text = linkText,
		placeholder = generateLinkPlaceholder,
		onChanged = onLinkTextChanged,
		isDisabled = isDisabled,
		focusBehavior = highlight,
		iconTrailing = iconTrailing,
		width = UDim.new(1, 0), LayoutOrder = 2,
	}

	local children = {
		Header = header,
		Field = reactCreateElement(TextInput, props3),
	}
	return createElement(View, props2, children)
end

local function VIPServerConfigurationView(props)
	local tokens = useTokens()

	return React.createElement(Sheet.Root, {
		onClose = props.onDismiss,
		preferCenterSheet = true,
		snapPoints = snapPoints,
		defaultSnapPointIndex = #snapPoints,
		ref = props.focusRootRef,
		testId = "VIPServerConfigurationView",
	}, {
		Header = React.createElement(Sheet.Header, {}, {
			Title = React.createElement(Text, {
				Text = props.locales.title,
				tag = "auto-xy text-heading-small text-align-x-left content-emphasis",
			}),
		}),
		Content = React.createElement(
			Sheet.Content,
			{ LayoutOrder = 2 },
			{
				Body = React.createElement(
					View,
					{ tag = "col gap-large size-full-0 auto-y" },
					{
						Purchased = React.createElement(
							View,
							{ tag = "row align-y-center gap-small size-full-0 auto-y", LayoutOrder = 0 },
							{
								Icon = React.createElement(Icon, {
									name = IconName.CircleCheck,
									size = IconSize.Small,
									LayoutOrder = 1,
								}),
								Text = React.createElement(Text, {
									testId = "--purchase-prompt-text-purchased",
									Text = props.locales.purchased,
									tag = "fill auto-y text-body-medium text-wrap text-align-x-left content-default",
									LayoutOrder = 2,
								}),
							}
						),
						ServerName = React.createElement(TextInput, {
							testId = "--purchase-prompt-textinput-server-name",
							label = props.locales.serverName,
							text = props.serverName,
							onChanged = props.onServerNameChanged,
							width = UDim.new(1, 0),
							LayoutOrder = 1,
						}),
						WhoCanJoin = React.createElement(
							View,
							{ tag = "col gap-small size-full-0 auto-y", LayoutOrder = 2 },
							{
								Heading = React.createElement(Text, {
									Text = props.locales.whoCanJoin,
									tag = "auto-xy text-title-large content-emphasis",
									LayoutOrder = 1,
								}),
								Search = React.createElement(PeopleSearch, {
									viewProps = props,
									LayoutOrder = 2,
								}),
								AddedPlayers = renderAddedPlayerChips(props),
								InThisServer = React.createElement(Text, {
									Text = props.locales.inThisServer,
									tag = "auto-xy text-title-small content-default",
									LayoutOrder = 4,
								}),
								PlayerList = React.createElement(ScrollView, {
									Size = UDim2.fromScale(1, 0),
									AutomaticSize = Enum.AutomaticSize.Y,
									layout = {
										FillDirection = Enum.FillDirection.Vertical,
										Padding = UDim.new(0, tokens.Gap.Small),
									},
									scroll = {
										ScrollingDirection = Enum.ScrollingDirection.Y,
										AutomaticSize = Enum.AutomaticSize.Y,
										AutomaticCanvasSize = Enum.AutomaticSize.Y,
										CanvasSize = UDim2.fromScale(0, 0),
									},
									LayoutOrder = 5,
								}, renderPlayerList(props)),
							}
						),
						FriendsAllowed = React.createElement(
							View,
							{ tag = "row align-y-center gap-medium size-full-0 auto-y", LayoutOrder = 3 },
							{
								Text = React.createElement(
									View,
									{ tag = "col fill gap-xxsmall auto-y", LayoutOrder = 1 },
									{
										Label = React.createElement(Text, {
											Text = props.locales.friendsAllowed,
											tag = "auto-xy text-body-medium content-emphasis",
											LayoutOrder = 1,
										}),
										Description = React.createElement(Text, {
											Text = props.locales.friendsAllowedDescription,
											tag = "size-full-0 auto-y text-body-small text-wrap text-align-x-left content-muted",
											LayoutOrder = 2,
										}),
									}
								),
								Toggle = React.createElement(Toggle, {
									testId = "--purchase-prompt-toggle-friends-allowed",
									label = "",
									isChecked = props.friendsAllowed,
									onActivated = props.onFriendsAllowedChanged,
									LayoutOrder = 2,
								}),
							}
						),
						PrivateServerLink = renderPrivateServerLink(props),
						Error = if props.hasError
							then React.createElement(Text, {
								testId = "--purchase-prompt-text-error",
								Text = props.locales.somethingWentWrong,
								tag = "auto-xy text-body-medium content-system-alert",
								LayoutOrder = 5,
							})
							else nil,
					}
				),
			}
		),

		Actions = React.createElement(
			Sheet.Actions,
			{ LayoutOrder = 3 },
			{
				Continue = React.createElement(Button, {
					testId = "--purchase-prompt-button-continue",
					text = props.locales.continue,
					variant = ButtonVariant.Emphasis,
					fillBehavior = FillBehavior.Fill,
					onActivated = props.onSave,
					isLoading = props.isSaving,
				}),
			}
		),
	})
end

return VIPServerConfigurationView