local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)

local ImpressionsTagUtility = require(parent.Impressions).ImpressionsTagUtility

local function useSetupImpressionsTileTagging(p, p2: string, p3: number)
	React.useEffect(function()
		ImpressionsTagUtility.AddTag(p, p2, p3)
		return function()
			ImpressionsTagUtility.RemoveTag(p, p2, p3)
		end
	end, { p, p2, p3 })
end
return useSetupImpressionsTileTagging