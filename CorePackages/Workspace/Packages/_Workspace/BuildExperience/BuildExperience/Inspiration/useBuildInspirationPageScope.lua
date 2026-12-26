local Players = game:GetService("Players")

local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)

local chatConstants = require(BuildExperience.Chat.chatConstants)
local chatTypes = require(BuildExperience.Chat.chatTypes)
local GetBuildPromptDraftStore = require(BuildExperience.Stores.GetBuildPromptDraftStore)
local BuildInspirationConstants = require(script.Parent.BuildInspirationConstants)
local BuildInspirationPageScopeFields = require(script.Parent.BuildInspirationPageScopeFields)

local usePageScopeRef = SduiSharedUtilities.usePageScopeRef

local function usePageScopeFunction(pageScopeRef, p: string, p2) -- 2 equivalent calls inferred from this helper
	React.useEffect(function()
		if pageScopeRef == nil or p2 == nil then
			return nil
		end

		pageScopeRef.set(p, function()
			return p2
		end)
		return function()
			if pageScopeRef.get(p) == p2 then
				pageScopeRef.set(p, nil)
			end
		end
	end, { pageScopeRef, p, p2 })
end

local function useBuildInspirationPageScope(p: string, p2)
	local pageScopeRef = usePageScopeRef(p)
	local onOpenChat = p2.onOpenChat

	local result = React.useMemo(function()
		if onOpenChat == nil then
			return nil
		end
		return function(text: string)
			GetBuildPromptDraftStore().queueDraft({ text = text })
			onOpenChat({
				experienceName = chatConstants.BUILD_CHAT_PAGE_TITLE,
				isNewGameTarget = true,
				creatorName = if Players.LocalPlayer then Players.LocalPlayer.Name else nil,
			}, BuildInspirationConstants.ChatOpenSource)
		end
	end, { onOpenChat })

	usePageScopeFunction(pageScopeRef, BuildInspirationPageScopeFields.OpenChatWithPrompt, result) -- inferred equivalent call
	usePageScopeFunction(pageScopeRef, BuildInspirationPageScopeFields.OpenSeeMore, p2.onOpenSeeMore) -- inferred equivalent call
end

return useBuildInspirationPageScope