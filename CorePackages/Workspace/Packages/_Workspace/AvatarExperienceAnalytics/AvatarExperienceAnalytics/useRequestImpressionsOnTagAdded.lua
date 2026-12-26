local CollectionService = game:GetService("CollectionService")
local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local AppCommonLib = require(parent.AppCommonLib)
local React = require(parent.React)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local avatarScreen = require(parent.AvatarExperienceNavigation).Enums.AvatarScreen
local UnifiedEventLogConstants = require(script.Parent.UnifiedEventLogConstants)
local UnifiedEventPageStore = require(script.Parent.Store.UnifiedEventPageStore)

local set = {
	[RobloxAppEnums.AppPage.AvatarExperienceWrapper] = true,
	[RobloxAppEnums.AppPage.AvatarExperienceWrapperTransparent] = true,
	[RobloxAppEnums.SwitchTab.AvatarExperienceTab] = true,
}
for _, key in avatarScreen do
	set[key] = true
end

local function isAppOnOtherPage(): boolean -- 1 equivalent call inferred from this helper
	local navigationPage = UnifiedEventPageStore.getPageFields().navigationPage
	return navigationPage ~= UnifiedEventPageStore.UNKNOWN and not set[navigationPage]
end

local function useRequestImpressionsOnTagAdded(p, object)
	React.useEffect(function()
		local thread
		local instanceAddedSignal = CollectionService:GetInstanceAddedSignal(UnifiedEventLogConstants.TAG_NAME)
		local connection = instanceAddedSignal:Connect(function(instance)
			local current = p.current
			if thread or not current or not instance:IsDescendantOf(current) then
				return
			end

			thread = task.delay(0, function()
				thread = nil
				if isAppOnOtherPage() then -- inferred equivalent call
					return
				end
				object:fire()
			end)
		end)

		return function()
			connection:Disconnect()
			if thread then
				task.cancel(thread)
			end
		end
	end, { p, object })
end

return useRequestImpressionsOnTagAdded