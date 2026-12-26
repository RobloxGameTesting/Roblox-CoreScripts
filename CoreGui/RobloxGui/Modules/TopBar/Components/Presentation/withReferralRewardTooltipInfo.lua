local CorePackages = game:GetService("CorePackages")
local React = require(CorePackages.Packages.React)
local HttpRequest = require(CorePackages.Packages.HttpRequest)

local FFlagLuaAppDefaultHttpRetry = require(CorePackages.Workspace.Packages.SharedFlags).FFlagLuaAppDefaultHttpRetry
local config = HttpRequest.config({
	requestFunction = function(p, p2, p3)
		return HttpRequest.requestFunctions.HttpRbxApi(p, p2, p3)
	end,
	maxRetryCount = if FFlagLuaAppDefaultHttpRetry
		then game:DefineFastInt("WithReferralRewardTooltipInfoHttpRetryCount", 4)
		else nil,
})
local Url = require(CorePackages.Workspace.Packages.Http).Url
local useLocalization = require(CorePackages.Workspace.Packages.Localization).Hooks.useLocalization
local Cryo = require(CorePackages.Packages.Cryo)

function GetReferralRewardTooltipInfo()
	local queryString = Url:makeQueryString({ UniverseId = game.GameId })
	local text = string.format("%sreferral-reward-metadata/v1/get-reward-metadata?%s", Url.APIS_URL, queryString)
	return config(text, "GET")
end

function withReferralRewardTooltipInfo(p)
	return function(p2)
		local joined = Cryo.Dictionary.join(p2, { referralRewardTooltipText = "" })
		local referralRewardName, setReferralRewardName = React.useState("")
		React.useEffect(function()
			GetReferralRewardTooltipInfo():andThen(function(p)
				if p and p.responseBody and p.responseBody.name then
					setReferralRewardName(p.responseBody.name)
					task.delay(4, function()
						setReferralRewardName("")
					end)
				end
			end):catch(function(message)
				warn(message)
			end)
		end, {})
		local localization = useLocalization({
			referralRewardTooltipText = {
				"CoreScripts.TopBar.RobloxMenuReferralRewardTooltip",
				referralRewardName = referralRewardName,
			},
		})
		if referralRewardName ~= "" then
			joined = Cryo.Dictionary.join(joined, {
				referralRewardTooltipText = localization.referralRewardTooltipText,
			})
		end
		return React.createElement(p, joined)
	end
end

return withReferralRewardTooltipInfo