local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")

local LocalPlayer = Players.LocalPlayer
local parent = script.Parent.Parent
local parent2 = parent.Parent

local React = require(CorePackages.Packages.React)
local Signals = require(CorePackages.Packages.Signals)
local UIBlox = require(CorePackages.Packages.UIBlox)
local Otter = require(CorePackages.Packages.Otter)
local LeaderboardStore = require(CorePackages.Workspace.Packages.LeaderboardStore)
local PlayerList = require(CorePackages.Workspace.Packages.PlayerList)
local Enabled = require(CorePackages.Workspace.Packages.Chrome).Enabled

local useLayoutValues = PlayerList.Common.useLayoutValues
local usePlayerListFocusNavigation = PlayerList.Hooks.usePlayerListFocusNavigation

local useStyle = UIBlox.Core.Style.useStyle

local IconButton = UIBlox.App.Button.IconButton
local IconSize = UIBlox.App.ImageSet.Enum.IconSize
local iconSize = UIBlox.App.ImageSet.getIconSize(IconSize.Small)

local Images = UIBlox.App.ImageSet.Images

local PlayerEntryContainer = require(parent2.Components.Container.PlayerEntryContainer)
local TeamListContainer = require(parent2.Components.Container.TeamListContainer)
local TitleBarContainer = require(parent2.Components.Container.TitleBarContainer)

local PlayerDropDown = require(parent.Presentation.PlayerDropDown)

local FFlagPlayerListFixMobileScrolling = require(parent2.Flags.FFlagPlayerListFixMobileScrolling)

local FFlagPlayerListDropDownGuardMissingRelationship = require(parent2.Flags.FFlagPlayerListDropDownGuardMissingRelationship)
local defineFastFlag = game:DefineFastFlag("DisablePlayerListDisplayCloseBtn", false)
local FFlagPlayerListTwoTabsOnLegacy = PlayerList.Flags.FFlagPlayerListTwoTabsOnLegacy
local LegacyTwoTabsBody = PlayerList.Presentation.LegacyTwoTabsBody

local v = Enabled() and not defineFastFlag

local options = {
	dampingRatio = 1,
	frequency = 4,
}

local function PlayerListDisplayView(props)
	local layoutValues = useLayoutValues()
	local style = useStyle()
	local backgroundTransparency = (layoutValues.OverrideBackgroundTransparency or 0)
		* style.Settings.PreferredTransparency

	local playerListFocusNavigation = usePlayerListFocusNavigation()

	local ref = React.useRef(nil)
	local ref2 = React.useRef(Otter.createSingleMotor(0))

	local state, setState = React.useState(Vector2.new(0, 0))
	local state2, setState2 = React.useState(100)
	local state3, setState3 = React.useState(0)
	local state4, setState4 = React.useState(true)

	local dropDownPlayerDimensionY, setDropDownPlayerDimensionY = React.useState(Vector2.new(0, 0))

	local state5, setState5 = React.useState(0)
	local state6, setState6 = React.useState(0)

	local positionY, setPositionY = React.useState(0)
	local state7, setState7 = React.useState(nil)

	local binding, v2 = React.createBinding(0)
	local binding2, fn = React.createBinding(0)
	local binding3, fn2 = React.createBinding(0)
	local mapped = React.joinBindings({
		binding,
		binding2,
		binding3,
	}):map(function(list)
		local item = list[1]
		local item2 = list[2]
		local item3 = list[3]
		return item2 + (item3 - item2) * item
	end)

	local callback = React.useCallback(function(guiObject)
		setState6(guiObject.AbsoluteSize.Y)
	end, {})

	local callback2 = React.useCallback(function(guiObject)
		setState2(guiObject.AbsoluteSize.Y)
	end, {})

	local callback3 = React.useCallback(function(scrollingFrame)
		setState(scrollingFrame.CanvasPosition)
	end, {})

	local callback4 = React.useCallback(function(guiObject)
		setState3(guiObject.AbsolutePosition.Y)
	end, {})

	local callback5 = React.useCallback(function()
		if not props.isSmallTouchDevice then
			return false
		end

		local v = props.teamList and props.teamList.getCount(false) > 0 or false
		local flag = props.gameStatsCount > 0

		return v or flag
	end, { props.gameStatsCount, props.isSmallTouchDevice, props.teamList })

	React.useEffect(function()
		ref2.current:onStep(v2)
		ref2.current:onComplete(function(p)
			if p == 0 then
				setState4(true)
			end
		end)
	end, { v2 })

	React.useEffect(function()
		if props.isSmallTouchDevice then
			setState4(not props.isMinimized)
		else
			if ref2.current then
				ref2.current:setGoal(Otter.spring(if props.isMinimized then 1 else 0, options))
			end
			if props.isMinimized then
				setState4(false)
			end
		end
	end, { props.isSmallTouchDevice, props.isMinimized, ref2.current })

	React.useEffect(function()
		local v = state2 - 8
		if props.gameStatsCount > 0 then
			local titleBarSizeY = layoutValues.TitleBarSizeY or 0
			v -= titleBarSizeY
		end

		local min = math.min(state6, v)
		setState5(min)
	end, { state2, state6, props.gameStatsCount, layoutValues.TitleBarSizeY })

	React.useEffect(function()
		local x = dropDownPlayerDimensionY.X
		local y = dropDownPlayerDimensionY.Y

		local current = ref.current

		if props.isSmallTouchDevice or not current then
			setPositionY(x)
			setState7(nil)
		else
			local y2 = x - current.AbsolutePosition.Y
			if y2 + y >= current.AbsoluteSize.Y then
				local y3 = y2 + y - current.AbsoluteSize.Y
				setPositionY(y2 - y3)
				setState7(Vector2.new(0, current.CanvasPosition.Y + y3))
			else
				setPositionY(y2)
				setState7(nil)
			end
		end
	end, { dropDownPlayerDimensionY, props.isSmallTouchDevice, ref.current })

	React.useEffect(
		function()
			if props.isVisible and props.isSmallTouchDevice and props.isUsingGamepad and not props.dropDownVisible then
				playerListFocusNavigation.getFocus()
			end
		end,
		{
			playerListFocusNavigation,
			props.isVisible,
			props.isSmallTouchDevice,
			props.isUsingGamepad,
			props.dropDownVisible,
		}
	)

	React.useEffect(function()
		if not props.isVisible then
			local isDescendant = ref.current
				and GuiService.SelectedCoreObject
				and GuiService.SelectedCoreObject:IsDescendantOf(ref.current)
			playerListFocusNavigation.cleanup(isDescendant)
		end
	end, { playerListFocusNavigation, props.isVisible })

	local registerPlayerInstance = React.useCallback(function(_: number, titlePlayerInstance, _)
		playerListFocusNavigation.setTitlePlayerInstance(titlePlayerInstance)
	end, { playerListFocusNavigation })

	local unregisterPlayerInstance = React.useCallback(function(_: number)
		playerListFocusNavigation.setTitlePlayerInstance(nil)
	end, { playerListFocusNavigation })

	local elements = {}

	elements.UIListLayout = React.createElement("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = Enum.FillDirection.Vertical,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = if props.isDirectionalPreferred then UDim.new(0, layoutValues.EntryPadding) else nil,
	})

	if LocalPlayer and props.isSmallTouchDevice and callback5() then
		elements.TitlePlayer = React.createElement(PlayerEntryContainer, {
			entrySizeX = props.entrySizeX,
			layoutOrder = -3,
			titlePlayerEntry = true,
			player = LocalPlayer,
			playerIconInfo = props.playerIconInfo[LocalPlayer.UserId] or { isPlaceOwner = false },
			playerRelationship = props.playerRelationship[LocalPlayer.UserId] or {
				isBlocked = false,
				friendStatus = Enum.FriendStatus.NotFriend,
				isFollowing = false,
				isFollower = false,
			},
			setDropDownPlayerDimensionY = setDropDownPlayerDimensionY,
			registerPlayerInstance = registerPlayerInstance,
			unregisterPlayerInstance = unregisterPlayerInstance,
			setSelectedPlayerId = playerListFocusNavigation.setSelectedPlayerId,
		})
		elements.BottomDiv = React.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 1),
			Position = UDim2.new(0, 0, 0, 0),
			AnchorPoint = Vector2.new(0, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 0.8,
			LayoutOrder = -2,
		})
	end

	if props.isSmallTouchDevice then
		elements.TitleBar = React.createElement(TitleBarContainer, {
			size = UDim2.new(1, 0, 0, layoutValues.TitleBarSizeY),
			entrySizeX = props.entrySizeX,
			layoutOrder = -1,
			contentsVisible = state4,
			isSmallTouchDevice = true,
		})
	end

	if props.teamListCount > 0 then
		props.teamList.iterateData(function(teamId, teamData)
			elements["TeamList_" .. tostring(teamId)] = React.createElement(TeamListContainer, {
				entrySizeX = props.entrySizeX,
				teamId = teamId,
				teamData = teamData,
				playerIconInfos = props.playerIconInfo,
				playerRelationships = props.playerRelationship,
				setDropDownPlayerDimensionY = setDropDownPlayerDimensionY,
				registerTeamInstance = playerListFocusNavigation.registerTeamInstance,
				unregisterTeamInstance = playerListFocusNavigation.unregisterTeamInstance,
				setSelectedPlayerId = playerListFocusNavigation.setSelectedPlayerId,
				isSmallTouchDevice = props.isSmallTouchDevice,
				isDirectionalPreferred = props.isDirectionalPreferred,
			})
		end, false)
	end

	if props.isSmallTouchDevice then
		local scrollingEnabled = true
		if not FFlagPlayerListFixMobileScrolling then
			scrollingEnabled = not props.dropDownVisible
		end

		local serverBody = React.createElement("ScrollingFrame", {
			Active = FFlagPlayerListFixMobileScrolling,
			Size = UDim2.fromScale(1, 1),
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			ScrollBarImageColor3 = layoutValues.ScrollImageColor,
			ScrollBarImageTransparency = layoutValues.ScrollImageTransparency,
			BorderSizePixel = 0,
			ScrollBarThickness = layoutValues.ScrollBarSizeMobile,
			VerticalScrollBarInset = Enum.ScrollBarInset.None,
			HorizontalScrollBarInset = Enum.ScrollBarInset.None,
			ClipsDescendants = true,
			ScrollingEnabled = scrollingEnabled,
			ElasticBehavior = Enum.ElasticBehavior.Never,
			Selectable = false,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			SelectionGroup = true,
			SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
			SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
			SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
			SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
			ref = ref,
			[React.Change.CanvasPosition] = callback3,
			[React.Change.AbsoluteSize] = callback2,
		}, elements)

		if not FFlagPlayerListTwoTabsOnLegacy then
			return serverBody
		end

		local color
		if Enabled() then
			color = style.Theme.BackgroundUIContrast.Color
		else
			color = style.Theme.BackgroundContrast.Color
		end

		return React.createElement("Frame", {
			Size = layoutValues.PlayerScrollListSizeTwoTabsOnLegacy,
			BackgroundTransparency = 1,
		}, {
			TwoTabsBody = React.createElement(LegacyTwoTabsBody, {
				serverBody = serverBody,
				isVisible = props.isVisible,
				isDirectionalPreferred = props.isDirectionalPreferred,
				backgroundColor = color,
				backgroundTransparency = backgroundTransparency,
			}),
		})
	end
	if props.isDirectionalPreferred then
		local serverBody = React.createElement("ScrollingFrame", {
			Size = UDim2.new(1, 0, 1, 0),
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			ScrollBarImageColor3 = layoutValues.ScrollImageColor,
			ScrollBarImageTransparency = layoutValues.ScrollImageTransparency,
			BorderSizePixel = 0,
			ScrollBarThickness = 6,
			VerticalScrollBarInset = Enum.ScrollBarInset.Always,
			ClipsDescendants = true,
			ScrollingEnabled = not props.dropDownVisible,
			Selectable = false,
			CanvasPosition = props.dropDownVisible and state7 or state,
			ref = ref,
			[React.Change.CanvasPosition] = callback3,
		}, elements)

		return React.createElement("Frame", {
			Position = layoutValues.PlayerScrollListPosition,
			Size = layoutValues.PlayerScrollListSize,
			BackgroundTransparency = 1,

			[React.Change.AbsoluteSize] = callback2,
		}, {
			TenFootScrollingFrame = if not FFlagPlayerListTwoTabsOnLegacy then serverBody else nil,
			TwoTabsBody = if FFlagPlayerListTwoTabsOnLegacy
				then React.createElement(LegacyTwoTabsBody, {
					serverBody = serverBody,
					isVisible = props.isVisible,
					isDirectionalPreferred = props.isDirectionalPreferred,
					backgroundColor = if Enabled()
						then style.Theme.BackgroundUIContrast.Color
						else style.Theme.BackgroundContrast.Color,
					backgroundTransparency = backgroundTransparency,
				})
				else nil,
		})
	end

	local fadedBackgroundScaleDelta = layoutValues.FadedBackgroundScaleDelta or 0
	local scrollBarOffset = layoutValues.ScrollBarOffset or 0
	local scrollBarSize = layoutValues.ScrollBarSize or 0

	local color
	if Enabled() then
		color = style.Theme.BackgroundUIContrast.Color
	else
		color = style.Theme.BackgroundContrast.Color
	end

	fn(backgroundTransparency)
	fn2(layoutValues.FadedBackgroundTransparency or 0)

	local serverBody = React.createElement("Frame", {
		LayoutOrder = 3,
		Position = UDim2.new(0, 0, 0, 0),
		Size = UDim2.new(1, 0, 0, state5),
		BackgroundColor3 = color,
		BackgroundTransparency = mapped,
		BorderSizePixel = 0,

		[React.Change.AbsolutePosition] = callback4,
	}, {
		PlayerDropDown = if state4
			then React.createElement(PlayerDropDown, {
				contentsVisible = state4,
				selectedPlayer = if FFlagPlayerListDropDownGuardMissingRelationship then nil else props.dropDownPlayer,
				positionY = positionY,
				minPositionBoundY = -state3 + layoutValues.DropDownScreenSidePadding,
				maxPositionBoundY = props.screenSizeY - state3 - layoutValues.DropDownScreenSidePadding,
			})
			else nil,

		ScrollingFrameClippingFrame = React.createElement("Frame", {
			Visible = state4,
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
		}, {
			ScrollingFrame = React.createElement("ScrollingFrame", {
				Size = UDim2.new(1, -scrollBarOffset, 0, state5),
				CanvasSize = UDim2.new(0, 0, 0, 0),
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				ScrollBarImageColor3 = layoutValues.ScrollImageColor,
				ScrollBarImageTransparency = layoutValues.ScrollImageTransparency,
				BorderSizePixel = 0,
				ScrollBarThickness = layoutValues.ScrollBarSize,
				VerticalScrollBarInset = Enum.ScrollBarInset.Always,
				ClipsDescendants = false,
				ScrollingEnabled = not props.dropDownVisible,
				Selectable = false,
				CanvasPosition = props.dropDownVisible and state7 or state,
				ref = ref,
				[React.Change.CanvasPosition] = callback3,
			}, {
				OffsetUndoFrame = React.createElement("Frame", {
					Size = UDim2.new(1, scrollBarOffset + scrollBarSize, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					[React.Change.AbsoluteSize] = callback,
				}, elements),
			}),
		}),
	})

	local titleBar
	if props.gameStatsCount > 0 then
		titleBar = React.createElement(TitleBarContainer, {
			size = UDim2.new(1, 0, 0, layoutValues.TitleBarSizeY),
			entrySizeX = props.entrySizeX,
			layoutOrder = 2,
			contentsVisible = state4,
			showBackground = true,
			backgroundTransparency = mapped,
		})
	end

	return React.createElement("Frame", {
		Position = layoutValues.PlayerScrollListPosition,
		Size = layoutValues.PlayerScrollListSize,
		BackgroundTransparency = 1,

		[React.Change.AbsoluteSize] = callback2,
	}, {
		SizeOffsetFrame = React.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
		}, {
			UIScale = React.createElement("UIScale", {
				Scale = binding:map(function(value)
					return 1 - fadedBackgroundScaleDelta * value
				end),
			}),

			UIListLayout = React.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = Enum.FillDirection.Vertical,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
			}),

			TopRoundedRect = if not v
				then React.createElement("ImageLabel", {
					LayoutOrder = 1,
					BackgroundTransparency = 1,
					Image = "rbxasset://textures/ui/TopRoundedRect8px.png",
					ImageColor3 = color,
					ImageTransparency = mapped,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(8, 8, 24, 18),
					SliceScale = 0.5,
					Size = UDim2.new(1, 0, 0, 4),
				})
				else React.createElement("Frame", {
					LayoutOrder = 1,
					ClipsDescendants = true,
					Size = UDim2.new(1, 0, 0, iconSize + 2),
					BackgroundTransparency = 1,
				}, {
					DismissIconFrame = React.createElement("Frame", {
						Size = UDim2.new(1, 0, 0, (iconSize + 2) * 2),
						BackgroundColor3 = color,
						BackgroundTransparency = mapped,
					}, {
						DismissButton = React.createElement(IconButton, {
							position = UDim2.new(0, 1, 0, 1),
							iconSize = IconSize.Small,
							icon = Images["icons/navigation/close"],
							onActivated = props.dismissPlayerList,
						}),
						UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 7) }),
					}),
				}),

			TitleBar = if not FFlagPlayerListTwoTabsOnLegacy
				then props.gameStatsCount > 0 and React.createElement(TitleBarContainer, {
					size = UDim2.new(1, 0, 0, layoutValues.TitleBarSizeY),
					entrySizeX = props.entrySizeX,
					layoutOrder = 2,
					contentsVisible = state4,
					showBackground = true,
					backgroundTransparency = mapped,
				})
				else nil,

			ScrollingFrameContainer = if not FFlagPlayerListTwoTabsOnLegacy then serverBody else nil,

			TwoTabsBody = if FFlagPlayerListTwoTabsOnLegacy
				then React.createElement(LegacyTwoTabsBody, {
					titleBar = titleBar,
					serverBody = serverBody,
					isVisible = props.isVisible,
					isDirectionalPreferred = props.isDirectionalPreferred,
					layoutOrder = 2,
					platformBodyHeight = state5 + (props.gameStatsCount > 0 and layoutValues.TitleBarSizeY or 0),
					backgroundColor = color,
					backgroundTransparency = mapped,
				})
				else nil,

			BottomRoundedRect = if not v
				then React.createElement("ImageLabel", {
					LayoutOrder = 4,
					BackgroundTransparency = 1,
					Image = "rbxasset://textures/ui/BottomRoundedRect8px.png",
					ImageColor3 = color,
					ImageTransparency = mapped,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(8, 8, 24, 16),
					SliceScale = 0.5,
					Size = UDim2.new(1, 0, 0, 4),
				})
				else React.createElement("Frame", {
					LayoutOrder = 4,
					ClipsDescendants = true,
					Size = UDim2.new(1, 0, 0, 7),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
				}, {
					React.createElement("Frame", {
						Position = UDim2.new(0, 0, 0, -8),
						Size = UDim2.new(1, 0, 0, 14),
						BackgroundColor3 = color,
						BackgroundTransparency = mapped,
						BorderSizePixel = 0,
					}, {
						React.createElement("UICorner", { CornerRadius = UDim.new(0, 7) }),
					}),
				}),
		}),
	})
end

return React.memo(PlayerListDisplayView)