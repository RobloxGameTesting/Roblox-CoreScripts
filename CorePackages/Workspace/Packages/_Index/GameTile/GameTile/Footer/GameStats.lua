local GameTile = script:FindFirstAncestor("GameTile")
local GridTileGameStats = require(GameTile.Footer.GridTileGameStats)
local GridTileIconTextFooter = require(GameTile.Footer.GridTileIconTextFooter)
local getGameStatsRatingPercentageText = require(GameTile.Footer.getGameStatsRatingPercentageText)
local usePlayerCountText = require(GameTile.Footer.usePlayerCountText)
local getUserInputIsSelectionOnly = require(GameTile.Footer.getUserInputIsSelectionOnly)

local parent = GameTile.Parent
local Roact = require(parent.Roact)
local Colors = require(parent.Style).Colors
local Cryo = require(parent.Cryo)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local withStyle = UIBlox.Style.withStyle
local withTextSizeOffset = UIBlox.Core.Style.withTextSizeOffset
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Images = UIBlox.App.ImageSet.Images
local Interactable = UIBlox.Core.Control.Interactable
local TooltipOrientation = UIBlox.App.Dialog.Enum.TooltipOrientation
local withLocalization = require(parent.Localization).withLocalization
local SponsoredTooltipHover = require(parent.Ads).SponsoredTooltipHover
local FFlagLuaAppNarrowTileHideRating = require(parent.SharedFlags).FFlagLuaAppNarrowTileHideRating
local FFlagLuaAppNarrowTileHidePlayerCount = require(parent.SharedFlags).FFlagLuaAppNarrowTileHidePlayerCount
local FFlagLuaAppGenreRatingFooter = require(parent.SharedFlags).FFlagLuaAppGenreRatingFooter

local iconsstatusgamesrating_small = Images["icons/status/games/rating_small"]
local iconsstatusgamespeopleplaying_small = Images["icons/status/games/people-playing_small"]

local GameStats = Roact.PureComponent:extend("GameStats")

local fn
if not FFlagLuaAppGenreRatingFooter then
	fn = function(totalUpVotes, totalDownVotes)
		local text = "--"

		if totalUpVotes == nil or totalUpVotes < 0 then
			totalUpVotes = 0
		end

		if totalDownVotes == nil or totalDownVotes < 0 then
			totalDownVotes = 0
		end

		local sum = totalUpVotes + totalDownVotes

		if sum > 0 then
			text = tostring(math.floor(totalUpVotes / sum * 100))
		end

		return text
	end
end

function GameStats:renderSponsored(data)
	local theme = data.Theme
	local font = data.Font

	local v = if self.props.useLargerFont then font.Body else font.CaptionHeader
	local textSize = v.RelativeSize * font.BaseSize

	local function fn2(p)
		local sponsoredText = p.sponsoredText
		local sponsoredBlockFrame = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, {
			Layout = Roact.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, 4),
			}),
			SponsoredText = Roact.createElement("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				TextSize = textSize,
				TextColor3 = theme.TextEmphasis.Color,
				TextTransparency = theme.TextEmphasis.Transparency,
				FontFace = normalizeFontFace(
					if self.props.useLargerFont then data.Tokens.Typography.BodyLarge.Font else data.Tokens.Typography.CaptionLarge.Font
				),
				Text = sponsoredText,
				AutomaticSize = Enum.AutomaticSize.XY,
				LayoutOrder = 1,
			}),
			SponsoredTooltip = Roact.createElement(SponsoredTooltipHover, {
				tooltipOrientation = TooltipOrientation.Bottom,
				onActivateTooltip = self.props.onActivateSponsoredTooltip,
				size = UDim2.new(0, 16, 0, 16),
				color = theme.TextEmphasis.Color,
				layoutOrder = 2,
				selectable = getUserInputIsSelectionOnly(),
			}),
		})

		local yOffset = math.ceil(textSize)

		return Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, yOffset),
			Position = UDim2.new(0, 0, 1, 0),
			AnchorPoint = Vector2.new(0, 1),
			BackgroundColor3 = theme.UIDefault.Color,
			BackgroundTransparency = theme.UIDefault.Transparency,
			BorderSizePixel = 0,
		}, {
			SponsoredBlock = Roact.createElement(Interactable, {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				onStateChanged = function() end,
				[Roact.Event.Activated] = self.props.onActivateSponsoredTooltip,
			}, { SponsoredBlockFrame = sponsoredBlockFrame }),
		})
	end

	return withLocalization({ sponsoredText = "Feature.GamePage.Label.Sponsored" })(fn2)
end

function GameStats:renderGameStats(data, props, value: number?)
	local stats = props.stats

	local text
	if FFlagLuaAppGenreRatingFooter then
		text = getGameStatsRatingPercentageText(stats.totalUpVotes, stats.totalDownVotes)
	else
		text = fn(stats.totalUpVotes, stats.totalDownVotes)
	end
	local hasPlayerCount = stats.playerCount ~= nil
	if hasPlayerCount then
		local sum = stats.totalUpVotes + stats.totalDownVotes
		if sum > 0 then
			text ..= "%"
		end
		if props.isGridTile or props.isUnifiedGameTile then
			return Roact.createElement(GridTileGameStats, {
				playerCountText = props.playerCountText,
				ratingText = text,
				useLargerFont = self.props.useLargerFont,
				isUnifiedGameTile = props.isUnifiedGameTile,
				gameTileLayoutType = props.gameTileLayoutType,
				LayoutOrder = self.props.LayoutOrder,
				compactMetadataFormat = props.compactMetadataFormat,
				hideRating = if FFlagLuaAppNarrowTileHideRating then props.hideRating else nil,
				hidePlayerCount = if FFlagLuaAppNarrowTileHidePlayerCount then props.hidePlayerCount else nil,
			})
		end
		return self:renderFullGameStats(data, props, text, value)
	end
	return withLocalization({
		longRatingText = { "Feature.GameDetails.RatingPercentOnly", percentRating = text },
	})(function(p)
		return Roact.createElement(GridTileIconTextFooter, {
			icon = Images["icons/status/games/rating_small"],
			text = p.longRatingText,
			styleProps = {
				iconSize = 15,
				padding = 4,
			},
			useLargerFont = self.props.useLargerFont,
			isUnifiedGameTile = props.isUnifiedGameTile,
		})
	end)
end

function GameStats:renderFullGameStats(data, props, text, value: number?)
	local stats = props.stats
	local playerCount = stats.playerCount

	local playerCountText
	if playerCount then
		playerCountText = props.playerCountText
	end

	local theme = data.Theme
	local font = data.Font
	local textSize = font.BaseSize * font.CaptionSubHeader.RelativeSize
	local yOffset = math.ceil(textSize)
	local maxTextSize = textSize + data.Tokens.Size.Size_150
	yOffset = math.min(yOffset + (value or 0), maxTextSize)

	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, {
		VoteIcon = Roact.createElement(ImageSetLabel, {
			Size = UDim2.new(0.125, 0, 0, yOffset),
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			BackgroundTransparency = 1,
			Image = iconsstatusgamesrating_small,
			ImageColor3 = theme.TextDefault.Color,
			ImageTransparency = theme.TextDefault.Transparency,
			ScaleType = Enum.ScaleType.Fit,
		}),
		Vote = Roact.createElement("TextLabel", {
			Size = UDim2.new(0.35, 0, 0, yOffset),
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromScale(0.15, 0.5),
			Text = text,
			FontFace = normalizeFontFace(data.Tokens.Typography.CaptionLarge.Font),
			TextColor3 = theme.TextDefault.Color,
			TextTransparency = theme.TextDefault.Transparency,
			TextSize = textSize,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Bottom,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, {
			UiTextSizeConstraint = Roact.createElement("UITextSizeConstraint", {
				MaxTextSize = maxTextSize,
			}),
		}),
		PlayerIcon = if playerCountText ~= nil
			then Roact.createElement(ImageSetLabel, {
				Size = UDim2.new(0.125, 0, 0, yOffset),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0, 0.5),
				Image = iconsstatusgamespeopleplaying_small,
				ImageColor3 = theme.TextDefault.Color,
				ImageTransparency = theme.TextDefault.Transparency,
				ScaleType = Enum.ScaleType.Fit,
			})
			else nil,

		PlayerCount = if playerCountText ~= nil
			then Roact.createElement("TextLabel", {
				Size = UDim2.new(0.35, 0, 0, yOffset),
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromScale(0.65, 0.5),
				Text = playerCountText,
				FontFace = normalizeFontFace(data.Tokens.Typography.CaptionLarge.Font),
				TextColor3 = theme.TextDefault.Color,
				TextTransparency = theme.TextDefault.Transparency,
				TextSize = textSize,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Bottom,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, {
				UiTextSizeConstraint = Roact.createElement("UITextSizeConstraint", {
					MaxTextSize = maxTextSize,
				}),
			})
			else nil,
	})
end

function GameStats:renderConcurrentUsersPill(data, props)
	local playerCountText = props.playerCountText
	local font = data.Font
	local textSize = font.BaseSize * font.Footer.RelativeSize

	return Roact.createElement("Frame", {
		Size = UDim2.new(0, 0, 0, 23),
		Position = UDim2.new(1, -8, 1, -8),
		AnchorPoint = Vector2.new(1, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 0,
		BackgroundColor3 = Colors.Black,
	}, {
		Corner = Roact.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
		Padding = Roact.createElement("UIPadding", {
			PaddingTop = UDim.new(0, 2),
			PaddingRight = UDim.new(0, 8),
			PaddingBottom = UDim.new(0, 2),
			PaddingLeft = UDim.new(0, 15),
		}),
		Layout = Roact.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			Padding = UDim.new(0.15, 0),
		}),
		PillIcon = Roact.createElement(ImageSetLabel, {
			Size = UDim2.new(0.7, 0, 0.7, 0),
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
			BackgroundTransparency = 1,
			LayoutOrder = 1,
			Image = iconsstatusgamespeopleplaying_small,
			ImageColor3 = Colors.White,
			ImageTransparency = 0,
			ScaleType = Enum.ScaleType.Fit,
		}),
		PillPlayerCount = Roact.createElement("TextLabel", {
			Size = UDim2.new(0, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
			LayoutOrder = 2,
			Text = playerCountText,
			FontFace = normalizeFontFace(data.Tokens.Typography.CaptionSmall.Font),
			TextColor3 = Colors.White,
			TextTransparency = 0,
			TextSize = textSize,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Bottom,
		}),
	})
end

function GameStats:render()
	local stats = self.props.stats
	if stats == nil then
		return nil
	end

	local function fn2(data, value: number?)
		if stats.isSponsored and stats.isShowSponsoredLabel then
			return self:renderSponsored(data)
		elseif stats.displayConcurrentUsersPill then
			return self:renderConcurrentUsersPill(data, self.props)
		end
		if self.props.hideGameStats then
			return nil
		end
		return self:renderGameStats(data, self.props, value)
	end

	return withTextSizeOffset(function(p)
		return withStyle(function(data)
			return fn2(data, p)
		end)
	end)
end

local function GameStats2(p)
	local playerCount = p.stats and p.stats.playerCount or nil
	local playerCountText = usePlayerCountText(playerCount)

	return Roact.createElement(
		GameStats,
		Cryo.Dictionary.join(p, { playerCountText = playerCountText })
	)
end

return GameStats2