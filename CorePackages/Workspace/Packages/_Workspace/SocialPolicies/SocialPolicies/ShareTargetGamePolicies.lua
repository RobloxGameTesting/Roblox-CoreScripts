local function ShareTargetGamePolicies(p)
	return {
		shouldShowCreatorName = function()
			local showShareTargetGameCreator = p.ShowShareTargetGameCreator
			if showShareTargetGameCreator ~= nil then
				return showShareTargetGameCreator
			end

			return false
		end,
	}
end

return ShareTargetGamePolicies