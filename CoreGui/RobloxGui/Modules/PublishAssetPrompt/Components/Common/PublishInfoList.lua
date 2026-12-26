local CorePackages = game:GetService("CorePackages")
local React = require(CorePackages.Packages.React)
local ItemInfoList = require(CorePackages.Workspace.Packages.ItemDetails).ItemInfoList
local useLocalization = require(CorePackages.Workspace.Packages.Localization).Hooks.useLocalization

local HttpRbxApiService = game:GetService("HttpRbxApiService")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local httpRequest = require(RobloxGui.Modules.Common.httpRequest)
local result = httpRequest(HttpRbxApiService)

local GetGameNameAndDescription = require(CorePackages.Workspace.Packages.GameDetailRodux).GetGameNameAndDescription

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function PublishInfoList(props)
	local ref = React.useRef(false)

	assert(LocalPlayer, "LocalPlayer must not be nil")
	local name = LocalPlayer.Name
	local infoData, setInfoData = React.useState(nil)
	local typeName = props.typeName
	local layoutOrder = props.LayoutOrder

	local localization = useLocalization({
		creatorText = "Feature.Catalog.Label.Filter.Creator",
		attributionText = "Feature.Catalog.Label.Attribution",
		typeText = "Feature.Catalog.Label.CategoryType",
	})

	React.useEffect(function()
		ref.current = true
		GetGameNameAndDescription(result, game.GameId):andThen(function(p)
			if ref.current and p.Name then
				setInfoData(p.Name)
			end
		end)
		return function()
			ref.current = false
		end
	end, {})

	return React.createElement(ItemInfoList, {
		rowData = {
			{
				infoName = localization.creatorText,
				infoData = name,
				hasVerifiedBadge = LocalPlayer.HasVerifiedBadge,
				isLoading = name == nil,
				Selectable = false,
			},
			{
				infoName = localization.attributionText,
				infoData = infoData,
				isLoading = infoData == nil,
				Selectable = false,
			},
			{
				infoName = localization.typeText,
				infoData = typeName,
				isLoading = typeName == nil,
				Selectable = false,
			},
		},
		LayoutOrder = layoutOrder,
	})
end

return PublishInfoList