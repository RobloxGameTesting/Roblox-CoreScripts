local HttpService = game:GetService("HttpService")

local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SharedFlags = require(parent.SharedFlags)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local Types = require(script.Parent.Types)

local useComponentConfig = SduiSharedUtilities.useComponentConfig
local FFlagSduiReleaseSearchResultsPageState = SharedFlags.FFlagSduiReleaseSearchResultsPageState

local function useSectionTemplate(data)
	local section = data.section
	local robloxComponentType = data.robloxComponentType
	local inputData = data.inputData
	local profileWrapperContext = useProfileWrapperContext()
	local profileId = profileWrapperContext.profileId
	local configKey = `ProfileTemplateSection-{section}-{profileWrapperContext.profileSessionId or profileId}`

	local json = if inputData then HttpService:JSONEncode(inputData) else nil

	local templateApiRequestConfig = React.useMemo(function()
		if not json then
			return nil
		end
		local templateApiRequestConfig = SduiSharedUtilities.createTemplateApiRequestConfig({
			surfaceKey = "UserProfile",
			configKey = configKey,
			loadTimer = SduiSharedUtilities.SduiLoadTimer.createLoadTimer("UserProfile"),
			pageEntries = {
				{
					robloxComponentType = robloxComponentType,
					identifier = section,
					componentInputData = Cryo.Dictionary.join(
						HttpService:JSONDecode(json),
						{ profile_user_id = profileId }
					),
				},
			},
		})
		if templateApiRequestConfig then
			templateApiRequestConfig.concurrencyPolicy = SduiSharedUtilities.SduiRequestConcurrencyPolicy.LatestWins
		end
		return templateApiRequestConfig
	end, { configKey, section, robloxComponentType, json, profileId })

	local ref = React.useRef(false)
	React.useEffect(function()
		if not templateApiRequestConfig then
			return
		end

		SduiSharedUtilities.getSduiApiStore().fetchIfNeeded(templateApiRequestConfig, ref.current)
		ref.current = true
	end, { templateApiRequestConfig })

	React.useEffect(function()
		return function()
			if FFlagSduiReleaseSearchResultsPageState then
				SduiSharedUtilities.getSduiApiStore().releaseConfigKey(configKey)
			end
		end
	end, { configKey })

	return useComponentConfig(configKey), configKey
end

return useSectionTemplate