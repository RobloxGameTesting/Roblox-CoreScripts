local SocialLibraries = script:FindFirstAncestor("SocialLibraries")
local dependencies = require(SocialLibraries.dependencies)
local Roact = dependencies.Roact
local llama = dependencies.llama

local UIBlox = dependencies.UIBlox
local PlayerTile = UIBlox.App.Tile.PlayerTile
local Interactable = UIBlox.Core.Control.Interactable

local getUserAvatarImage = require(SocialLibraries.User.getUserAvatarImage)
local PlayerName = require(script.Parent.PlayerName)
local StyleTypes = require(script.Parent.StyleTypes)
local Constants = require(script.Parent.Constants)

local function onStateChanged() end

local v = {
	tileSize = Constants.TILE_SIZE,
	nameTopPadding = Constants.NAME_TOP_PADDING,
	contextualTopPadding = Constants.CONTEXTUAL_TOP_PADDING,
}

local function CarouselUserTile(p)
	local joined = llama.Dictionary.join(v, p)
	local tileSize = joined.tileSize

	local function fn() -- 1 equivalent call inferred from this helper
		if joined.renderButtons then
			return (joined.renderButtons())
		end
		return nil
	end

	local function fn2()
		if joined.renderPlayerTile then
			return (joined.renderPlayerTile())
		end
		return (Roact.createElement(PlayerTile, {
			tileSize = UDim2.fromOffset(joined.tileSize, joined.tileSize),
			thumbnail = getUserAvatarImage(joined.userId),
			onActivated = joined.onActivatedTile,
			buttons = fn(), -- inferred equivalent call
		}))
	end

	local function fn3() -- 1 equivalent call inferred from this helper
		if joined.renderContextualInfo then
			return (joined.renderContextualInfo())
		end
		return nil
	end

	local function fn4()
		if joined.renderPlayerName then
			return (joined.renderPlayerName())
		end
		return joined.userName and Roact.createElement(PlayerName, {
			name = joined.userName,
			width = joined.tileSize,
		}) or nil
	end

	return Roact.createElement("Frame", {
		LayoutOrder = joined.layoutOrder,
		Size = UDim2.fromOffset(tileSize, 0),
		BackgroundTransparency = 1,
	}, {
		UIListLayout = Roact.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		PlayerTileFrame = Roact.createElement("Frame", {
			LayoutOrder = 1,
			Size = UDim2.fromOffset(tileSize, tileSize),
			BackgroundTransparency = 1,
		}, { PlayerTile = fn2() }),
		NameTopPadding = if joined.nameTopPadding
			then Roact.createElement("Frame", {
				LayoutOrder = 2,
				Size = UDim2.fromOffset(0, joined.nameTopPadding),
				BackgroundTransparency = 1,
			})
			else nil,

		UserInfo = Roact.createElement(Interactable, {
			LayoutOrder = 3,
			[Roact.Event.Activated] = joined.onActivatedContextual,
			AutomaticSize = Enum.AutomaticSize.XY,
			onStateChanged = onStateChanged,
			BackgroundTransparency = 1,
		}, {
			UIListLayout = Roact.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			PlayerNameFrame = Roact.createElement("Frame", {
				LayoutOrder = 1,
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.XY,
			}, { PlayerName = fn4() }),
			ContextualTopPadding = if joined.contextualTopPadding
				then Roact.createElement("Frame", {
					LayoutOrder = 2,
					Size = UDim2.fromOffset(0, joined.contextualTopPadding),
					BackgroundTransparency = 1,
				})
				else nil,

			ContextualInfoFrame = Roact.createElement("Frame", {
				LayoutOrder = 3,
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.XY,
			}, { ContextualInfo = fn3() }), -- inferred equivalent call
		}),
	})
end

return CarouselUserTile