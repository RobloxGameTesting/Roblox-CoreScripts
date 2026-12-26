local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local AvatarPolicies = require(parent.AvatarPolicies).AvatarPolicies
local React = require(parent.React)
local UniversalAppPolicy = require(parent.UniversalAppPolicy)

local AppFeaturePolicies = UniversalAppPolicy.AppFeaturePolicies
local RoactAppPolicy = UniversalAppPolicy.RoactAppPolicy

local policy = { AppFeaturePolicies, AvatarPolicies }

local function AvatarWorkshopPolicyProvider(props)
	return React.createElement(RoactAppPolicy.Provider, { policy = policy }, props.children)
end

return AvatarWorkshopPolicyProvider