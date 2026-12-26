local GameInvite = script:FindFirstAncestor("GameInvite")
local Context = GameInvite.Context
local parent = GameInvite.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local SharedFlags = require(parent.SharedFlags)
local FFlagGameInviteModalUnlockMouse = SharedFlags.FFlagGameInviteModalUnlockMouse
local FFlagKeepSideSheetOpenBesideMenu = SharedFlags.FFlagKeepSideSheetOpenBesideMenu

local GameInviteModalLayoutContext = require(Context.GameInviteModalLayoutContext)
local GameInviteModalManager = require(GameInvite.GameInviteModalManager)
local useInviteFriendsAreaBesideSideSheet = require(GameInvite.utils.useInviteFriendsAreaBesideSideSheet)

local useStyle = UIBlox.Core.Style.useStyle
local ImageSet = UIBlox.Core.ImageSet
local Images = UIBlox.App.ImageSet.Images

local rect = Rect.new(8, 8, 9, 9)

local function GameInviteModalWindow(p)
	local style = useStyle()
	local theme = style.Theme

	local gameInviteModalLayout = React.useContext(GameInviteModalLayoutContext)
	local isFullWidth = gameInviteModalLayout.isFullWidth
	local isFullHeight = gameInviteModalLayout.isFullHeight
	local modalSize = gameInviteModalLayout.modalSize

	local inviteFriendsAreaBesideSideSheet
	if FFlagKeepSideSheetOpenBesideMenu then
		inviteFriendsAreaBesideSideSheet = useInviteFriendsAreaBesideSideSheet()
	end
	if inviteFriendsAreaBesideSideSheet and not p.isSpatialPanel then
		return React.createElement(ImageSet.ImageSetButton, {
			Name = "GameInviteBesideSideSheet",
			Selectable = false,
			Size = UDim2.fromOffset(inviteFriendsAreaBesideSideSheet.size.X, inviteFriendsAreaBesideSideSheet.size.Y),
			Position = UDim2.fromOffset(
				inviteFriendsAreaBesideSideSheet.position.X,
				inviteFriendsAreaBesideSideSheet.position.Y
			),
			AnchorPoint = Vector2.zero,
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Active = false,
			Modal = false,
			ZIndex = 0,
		}, {
			GameInviteModalContainer = React.createElement(ImageSet.ImageSetButton, {
				Position = UDim2.fromScale(0, 0),
				Size = UDim2.fromScale(1, 1),
				AnchorPoint = Vector2.zero,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Image = Images["component_assets/circle_17"],
				ImageColor3 = theme.BackgroundDefault.Color,
				ImageTransparency = theme.BackgroundDefault.Transparency,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = rect,
				AutoButtonColor = false,
				ClipsDescendants = true,
				Selectable = false,
			}, p.children),
		})
	end

	local vector2, key, udim

	if isFullWidth or isFullHeight then
		vector2 = Vector2.new(0.5, 1)
		key = "component_assets/bullet_17"
		udim = UDim2.new(0.5, 0, 1, 0)
	else
		vector2 = Vector2.new(0.5, 0.5)
		key = "component_assets/circle_17"
		udim = UDim2.new(0.5, 0, 0.5, 0)
	end

	return React.createElement(ImageSet.ImageSetButton, {
		Selectable = false,
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = style.Theme.Overlay.Color,
		Transparency = style.Theme.Overlay.Transparency,
		AutoButtonColor = false,
		Modal = if FFlagGameInviteModalUnlockMouse then true else nil,
		ZIndex = 0,
		[React.Event.Activated] = function()
			GameInviteModalManager:closeModal()
		end,
	}, {
		GameInviteModalContainer = React.createElement(ImageSet.ImageSetButton, {
			Position = udim,
			Size = modalSize,
			AnchorPoint = vector2,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Image = Images[key],
			ImageColor3 = theme.BackgroundDefault.Color,
			ImageTransparency = theme.BackgroundDefault.Transparency,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = rect,
			AutoButtonColor = false,
			ClipsDescendants = true,
			Selectable = false,
		}, p.children),
	})
end

return GameInviteModalWindow