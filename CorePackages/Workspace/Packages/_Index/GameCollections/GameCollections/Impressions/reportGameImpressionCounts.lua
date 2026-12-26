local UserInputService = game:GetService("UserInputService")
local GameCollections = script:FindFirstAncestor("GameCollections")
local parent = GameCollections.Parent
local IsVRAppBuild = require(parent.AppCommonLib).IsVRAppBuild
local AppPage = require(parent.RobloxAppEnums).AppPage
local FFlagAppIaHomeCampaignSubTab = require(parent.SharedFlags).FFlagAppIaHomeCampaignSubTab

local text = "Other"
pcall(function()
	local platform = UserInputService:GetPlatform()
	if platform == Enum.Platform.Android then
		text = "Android"
	elseif platform == Enum.Platform.IOS then
		text = "iOS"
	elseif platform == Enum.Platform.Windows then
		text = "Win"
	elseif platform == Enum.Platform.UWP then
		text = "UWP"
	elseif platform == Enum.Platform.OSX then
		text = "Mac"
	elseif platform == Enum.Platform.XBox360 or platform == Enum.Platform.XBoxOne then
		text = "XBox"
	elseif
		platform == Enum.Platform.PS4
		or game:GetEngineFeature("PlatformEnumPS5") and platform == Enum.Platform.PS5
	then
		text = "PS"
	end
end)

return function(p, kind: string, p2: number, p3: number?)
	if not p or not p.Diag then
		return
	end

	if not kind then
		return
	end

	local text2 = "Other"
	if kind == AppPage.Home or kind == AppPage.Games then
		if p3 == 1 then
			text2 = "GamesList"
		elseif kind == AppPage.Home then
			text2 = "Home"
		else
			assert(kind == AppPage.Games, `{kind} should always be Games here`)
			text2 = "Games"
		end
	elseif kind == "recommended" then
		text2 = "GameDetail"
	elseif kind == AppPage.SearchPage then
		text2 = "SearchPage"
	elseif FFlagAppIaHomeCampaignSubTab and kind == AppPage.Campaign then
		if p3 == 1 then
			text2 = "GamesList"
		else
			text2 = "Campaign"
		end
	end

	local currentText = text

	if IsVRAppBuild() then
		currentText = "VR"
	end

	local text3 = currentText .. "-GameImps-" .. text2
	p.Diag:reportCounterSimple(text3, p2)
end