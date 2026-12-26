local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)

local useEdpVideoEligibilityViewModel = require(script.Parent.useEdpVideoEligibilityViewModel)

local function EdpVideoEligibilityContainer(data)
	local edpVideoEligibilityViewModel = useEdpVideoEligibilityViewModel({
		momentId = data.momentId,
		universeId = data.universeId,
	})
	if edpVideoEligibilityViewModel.status == "Loading" then
		return data.loadingContent
	elseif edpVideoEligibilityViewModel.status == "Eligible" then
		return data.content
	end

	return nil
end

return EdpVideoEligibilityContainer