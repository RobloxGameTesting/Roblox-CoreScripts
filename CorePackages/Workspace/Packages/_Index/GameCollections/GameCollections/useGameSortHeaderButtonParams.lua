local GameCollections = script:FindFirstAncestor("GameCollections")
local useNavigateToSeeAll = require(GameCollections.useNavigateToSeeAll)
local useNavigateToSortLinkWebView = require(GameCollections.useNavigateToSortLinkWebView)

local parent = GameCollections.Parent

local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local DiscoveryTypes = require(parent.DiscoveryTypes)
local FFlagLuaAppHeaderButtonText = require(parent.SharedFlags).FFlagLuaAppHeaderButtonText

local function useGameSortHeaderButtonParams(
	callback,
	data,
	flag: boolean,
	p: number?,
	p2: string?,
	p3: string?,
	p4: string,
	p5: string?,
	p6: string?,
	p7: string?,
	callback2
)
	local navigateToSeeAll = useNavigateToSeeAll(data, flag, p, p2, p3, p4)
	local callback3 = React.useCallback(function()
		navigateToSeeAll()
		callback()
	end, { navigateToSeeAll, callback })

	local navigateToSortLinkWebView = useNavigateToSortLinkWebView()
	local callback4 = React.useCallback(function()
		local id
		if data then
			id = if flag then data.topicId else data.gameSetTypeId
		end
		if p5 then
			navigateToSortLinkWebView(p5, p4, data and data.displayName or "", id)
		end
	end, { navigateToSortLinkWebView, p5, p4, data, flag })

	local callback5 = if p5 then callback4 else callback3
	local localization = useLocalization({ learnMore = "Feature.GameDetails.Label.LearnMore" })

	local v = if FFlagLuaAppHeaderButtonText and p7 then p7 elseif p5 then localization.learnMore else nil

	local callback6 = React.useCallback(
		function()
			if callback2 then
				callback2()
			elseif data and p6 then
				local id = if flag then data.topicId else data.gameSetTypeId
				navigateToSortLinkWebView(p6, p4, data and data.displayName or "", id)
			else
				callback5()
			end
		end,
		{
			navigateToSortLinkWebView,
			p6,
			p4,
			data,
			flag,
			callback5,
			callback2,
		}
	)

	return callback5, v, callback6
end

return useGameSortHeaderButtonParams