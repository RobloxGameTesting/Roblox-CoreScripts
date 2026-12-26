local parent = script.Parent
local parent2 = parent.Parent
local isSubjectToDesktopPolicies = require(parent2.SharedFlags).isSubjectToDesktopPolicies

local function SharePolicies(options)
	return {
		getAccountProviderName = function()
			return options.AccountProviderName or ""
		end,
		shouldShowGameDetailsShareButton = function()
			if isSubjectToDesktopPolicies() then
				return false
			end
			return options.GameDetailsShareButton or false
		end,
		shouldShowCatalogShareButton = function()
			if isSubjectToDesktopPolicies() then
				return false
			end
			return options.CatalogShareButton or false
		end,
		shouldShareToAccountProvider = function()
			return options.ShareToAccountProvider or false
		end,
		shouldInviteFromAccountProvider = function()
			return options.InviteFromAccountProvider or false
		end,
		getShareToAccountProviderTimeout = function()
			return options.ShareToAccountProviderTimeout or 5
		end,
	}
end

return SharePolicies