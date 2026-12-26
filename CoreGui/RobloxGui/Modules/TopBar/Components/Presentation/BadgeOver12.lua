local CorePackages = game:GetService("CorePackages")
local React = require(CorePackages.Packages.React)
local SignalsReact = require(CorePackages.Packages.SignalsReact)

local AppFonts = require(CorePackages.Workspace.Packages.Style).AppFonts
local UIBlox = require(CorePackages.Packages.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle
local DataHydration = require(CorePackages.Workspace.Packages.DataHydration)

local getAgeRecommendationStore = DataHydration.Game.getAgeRecommendationStore
local DataStatus = DataHydration.DataHydrationTypes.DataStatus

local isSideSheetEnabled = require(CorePackages.Workspace.Packages.InExperienceSideSheetUtils.isSideSheetEnabled)

return function()
	local style = useStyle()

	local udim = if isSideSheetEnabled then UDim2.fromOffset(-6, -2) else UDim2.fromOffset(0, 2)

	local gameId = tostring(game.GameId)
	local callback = React.useCallback(function(p)
		local fetchAgeRecommendation = getAgeRecommendationStore(p).getAndFetchAgeRecommendation(gameId)
		local status = fetchAgeRecommendation.status(p)

		if status == DataStatus.Failed then
			return "12+"
		elseif status == DataStatus.NotReady then
			return nil
		end

		local data = fetchAgeRecommendation.data(p)
		local minimumAgeDisplay = data and data.minimumAgeDisplay
		if minimumAgeDisplay then
			return minimumAgeDisplay
		end
		return "12+"
	end, { gameId })

	local text = SignalsReact.useSignalState(callback)
	if text == nil then
		return nil
	end

	return React.createElement("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = udim,
		Text = text or "12+",
		Font = AppFonts.default:getBold(),
		TextSize = 12,
		TextColor3 = style.Theme.TextEmphasis.Color,
		BackgroundColor3 = style.Theme.BackgroundUIContrast.Color,
		BackgroundTransparency = 0,
		AutomaticSize = Enum.AutomaticSize.XY,
		LineHeight = 1.25,
		ZIndex = 2,
	}, {
		Padding = React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, 2),
			PaddingBottom = UDim.new(0, 2),
			PaddingLeft = UDim.new(0, 6),
			PaddingRight = UDim.new(0, 6),
		}),
		Shape = React.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
	})
end