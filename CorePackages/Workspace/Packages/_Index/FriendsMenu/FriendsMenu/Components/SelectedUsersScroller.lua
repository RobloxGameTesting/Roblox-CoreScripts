local FriendsMenu = script:FindFirstAncestor("FriendsMenu")
local parent = FriendsMenu.Parent
local Context = FriendsMenu.Context

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local useLocalization = require(parent.Localization).Hooks.useLocalization
local Responsive = require(parent.Responsive)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local useFocusGuiObject = ReactFocusNavigation.useFocusGuiObject
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local useLastInputMode = FocusNavigationUtils.useLastInputMode

local useStyle = UIBlox.Core.Style.useStyle

local Constants = require(FriendsMenu.Constants)
local FriendsMenuUserCard = require(script.Parent.FriendsMenuUserCard)
local SelectedUsersContext = require(Context.SelectedUsersContext)

local function SelectedUsersScroller(p)
	local selectedUsers = React.useContext(SelectedUsersContext)
	local breakpointYOrLarger = Responsive.useBreakpointYOrLarger(Responsive.Keys.Medium)

	local lastInputMode = useLastInputMode()
	local focusGuiObject = useFocusGuiObject()

	local ref = React.useRef({})
	local ref2 = React.useRef(nil)

	local style = useStyle()
	local theme = style.Theme
	local font = style.Font

	local localization = useLocalization({
		selectedFriendsCountText = {
			"Feature.FriendsMenu.Label.SelectedFriendsCount",
			numerator = selectedUsers.selectedFriendsSize,
			denominator = p.selectionLimit,
		},
		selectedFriendsCountNoLimitText = {
			"Feature.FriendsMenu.Label.SelectedFriendsCountNoLimit",
			selectedCount = selectedUsers.selectedFriendsSize,
		},
	})

	local children = React.useMemo(function()
		ref.current = {}
		local children = {}
		children.UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
		})

		local list = {}
		for userId, userData in pairs(selectedUsers.selectedFriends) do
			table.insert(list, { userId = userId, userData = userData })
		end
		table.sort(list, function(a, b)
			return a.userData.layoutOrder < b.userData.layoutOrder
		end)

		for current, item in ipairs(list) do
			local userId = item.userId
			local userData = item.userData

			children["User-" .. tostring(userId)] = React.createElement(FriendsMenuUserCard, {
				displayName = userData.displayName,
				layoutOrder = userData.layoutOrder,
				userId = userId,
				unremovable = userData.unremovable,
				onRemoved = function()
					ref2.current = current
				end,
				ref = function(p)
					ref.current[current] = p
				end,
			})
		end
		return children
	end, { selectedUsers.selectedFriends })

	React.useEffect(function()
		if not ref2.current or lastInputMode ~= "Focus" then
			return
		end

		local current = ref.current
		local max = #current
		if max == 0 then
			ref2.current = nil
			return
		end

		local current2 = math.clamp(ref2.current, 1, max)
		local entry = current[current2]
		if entry and entry.Parent then
			focusGuiObject(entry)
		end

		ref2.current = nil
	end, { selectedUsers.selectedFriends, focusGuiObject, lastInputMode })

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = p.layoutOrder,
	}, {
		VerticalLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		SelectedFriendsText = React.createElement("TextLabel", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			FontFace = normalizeFontFace(style.Tokens.Typography.TitleLarge.Font),
			LayoutOrder = 0,
			Text = if p.selectionLimit
				then localization.selectedFriendsCountText
				else localization.selectedFriendsCountNoLimitText,
			TextColor3 = theme.TextEmphasis.Color,
			TextSize = font.BaseSize * font.Header2.RelativeSize,
			TextTransparency = theme.TextEmphasis.Transparency,
			TextXAlignment = Enum.TextXAlignment.Left,
		}),
		SelectedUsers = if selectedUsers.selectedFriendsSize ~= 0 and breakpointYOrLarger
			then React.createElement("ScrollingFrame", {
				Size = UDim2.new(1, 0, 0, Constants.FRIEND_MENU_CARD_SIZE),
				AutomaticCanvasSize = Enum.AutomaticSize.XY,
				BackgroundTransparency = 1,
				LayoutOrder = 1,
				ScrollBarThickness = 0,
				ScrollingDirection = Enum.ScrollingDirection.X,
				Selectable = false,
			}, children)
			else nil,
	})
end

return SelectedUsersScroller