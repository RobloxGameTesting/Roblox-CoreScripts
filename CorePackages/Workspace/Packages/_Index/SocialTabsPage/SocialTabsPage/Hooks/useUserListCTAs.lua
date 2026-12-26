local SocialTabsPage = script:FindFirstAncestor("SocialTabsPage")
local parent = SocialTabsPage.Parent

local React = require(parent.React)
local ProfileCtaService = require(parent.ProfileCtaService)
local ProfileCTAService = ProfileCtaService.ProfileCTAService

local function useUserListCTAs(list)
	local state, setState = React.useState({})

	React.useEffect(function()
		local result = ProfileCTAService.connectRealTimeUpdates()
		return function()
			result.Disconnect()
		end
	end, {})

	React.useEffect(function()
		if #list == 0 then
			return
		end
		local profileCTAs = ProfileCTAService.getProfileCTAs(list)
		setState(profileCTAs)
	end, { list })

	return state
end

return useUserListCTAs