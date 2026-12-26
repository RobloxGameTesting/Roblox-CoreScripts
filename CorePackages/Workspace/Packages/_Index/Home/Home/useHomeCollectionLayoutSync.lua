local Home = script:FindFirstAncestor("Home")
local parent = Home.Parent

local React = require(parent.React)
local startHomeCollectionLayoutSync = require(Home.startHomeCollectionLayoutSync)

local SharedFlags = require(parent.SharedFlags)
local FFlagEnableHomePageSduiPrefetch = SharedFlags.FFlagEnableHomePageSduiPrefetch

local function useHomeCollectionLayoutSync()
	React.useEffect(function()
		if not FFlagEnableHomePageSduiPrefetch then
			return
		end
		return startHomeCollectionLayoutSync()
	end, {})
end

return useHomeCollectionLayoutSync