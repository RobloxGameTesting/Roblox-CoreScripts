local SocialCommon = script:FindFirstAncestor("SocialCommon")
local parent = SocialCommon.Parent
local React = require(parent.React)
local Cryo = require(parent.Cryo)

local UIBlox = require(parent.UIBlox)
local PlayerTile = UIBlox.App.Tile.PlayerTile
local Interactable = UIBlox.Core.Control.Interactable
local getStandardSizeAvatarHeadShotRbxthumb = require(parent.UserLib).Utils.getStandardSizeAvatarHeadShotRbxthumb

local FFlagCarouselUserTileUseProfileFrameThumbnail = require(SocialCommon.Flags.FFlagCarouselUserTileUseProfileFrameThumbnail)

local PlayerName = require(script.Parent.PlayerName)
local Constants = require(script.Parent.Constants)

local function onStateChanged() end

local v = {
	tileSize = Constants.TILE_SIZE,
	nameTopPadding = Constants.NAME_TOP_PADDING,
	contextualTopPadding = Constants.CONTEXTUAL_TOP_PADDING,
}

local function CarouselUserTile(p)
	local joined = Cryo.Dictionary.join(v, p)
	local tileSize = joined.tileSize

	local playerTile
	if joined.renderPlayerTile then
		playerTile = joined.renderPlayerTile()
	else
		playerTile = React.createElement(PlayerTile, {
			title = "",
			tileSize = UDim2.fromOffset(joined.tileSize, joined.tileSize),
			thumbnail = if joined.headshotImageUrl
				then joined.headshotImageUrl
				else getStandardSizeAvatarHeadShotRbxthumb(
					joined.userId,
					FFlagCarouselUserTileUseProfileFrameThumbnail
				),
			onActivated = joined.onActivatedTile,
			buttons = if joined.renderButtons then joined.renderButtons() else nil,
			Selectable = true,
			buttonRef = joined.buttonRef,
		})
	end

	local function fn() -- 1 equivalent call inferred from this helper
		return if joined.renderContextualInfo then joined.renderContextualInfo() else nil
	end

	local function fn2()
		if joined.renderPlayerName then
			return (joined.renderPlayerName())
		end
		return joined.userName and React.createElement(PlayerName, {
			name = joined.userName,
			width = joined.tileSize,
		}) or nil
	end

	return React.createElement("Frame", {
		LayoutOrder = joined.layoutOrder,
		Size = UDim2.new(0, tileSize, 1, 0),
		BackgroundTransparency = 1,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		PlayerTileFrame = React.createElement("Frame", {
			LayoutOrder = 1,
			Size = UDim2.fromOffset(tileSize, tileSize),
			BackgroundTransparency = 1,
		}, { PlayerTile = playerTile }),
		NameTopPadding = if joined.nameTopPadding
			then React.createElement("Frame", {
				LayoutOrder = 2,
				Size = UDim2.fromOffset(0, joined.nameTopPadding),
				BackgroundTransparency = 1,
			})
			else nil,

		UserInfo = React.createElement(Interactable, {
			LayoutOrder = 3,
			[React.Event.Activated] = joined.onActivatedContextual,
			AutomaticSize = Enum.AutomaticSize.XY,
			onStateChanged = onStateChanged,
			BackgroundTransparency = 1,
			Selectable = false,
		}, {
			UIListLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			PlayerNameFrame = React.createElement("Frame", {
				LayoutOrder = 1,
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.XY,
			}, { PlayerName = fn2() }),
			ContextualTopPadding = if joined.contextualTopPadding
				then React.createElement("Frame", {
					LayoutOrder = 2,
					Size = UDim2.fromOffset(0, joined.contextualTopPadding),
					BackgroundTransparency = 1,
				})
				else nil,

			ContextualInfoFrame = React.createElement("Frame", {
				LayoutOrder = 3,
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.XY,
			}, { ContextualInfo = fn() }), -- inferred equivalent call
		}),
	})
end

return CarouselUserTile