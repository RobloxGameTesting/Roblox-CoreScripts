local ServerTriggeredModals = script:FindFirstAncestor("ServerTriggeredModals")
local parent = ServerTriggeredModals.Parent

local React = require(parent.React)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SharedFlags = require(parent.SharedFlags)

local SduiFeatureEntryPoint = SduiSharedUtilities.SduiFeatureEntryPoint

local Logger = require(ServerTriggeredModals.Logger)
local reportPromptImpression = require(ServerTriggeredModals.reportPromptImpression)
local sendModalImpressionEvent = require(parent.ServerTriggeredModalImpressions).sendModalImpressionEvent
local PromptStyle = require(ServerTriggeredModals.SduiV2.PromptStyle)
local usePromptEntries = require(ServerTriggeredModals.SduiV2.usePromptEntries)
local useModalSignalStore = require(ServerTriggeredModals.SignalStores.useModalSignalStore)
local FFlagPromptsActionEventLogging = require(ServerTriggeredModals.Flags.FFlagPromptsActionEventLogging)
local FFlagPromptsCoachmarkImpressionOnShow = SharedFlags.FFlagPromptsCoachmarkImpressionOnShow

local function CoachmarkRenderer(props)
	local surfaceConfig = props.surfaceConfig
	local hasShownKey = props.hasShownKey
	local modalSignalStore = useModalSignalStore()
	local state, setState = React.useState(false)

	React.useEffect(function()
		if not state and modalSignalStore.tryClaimPrimaryHandler(hasShownKey) then
			setState(true)
		end
		return function()
			if state then
				modalSignalStore.releasePrimaryHandler(hasShownKey)
			end
		end
	end, { state, hasShownKey, modalSignalStore })

	local promptEntries = usePromptEntries(surfaceConfig.configKey, PromptStyle.Coachmark)

	if not FFlagPromptsCoachmarkImpressionOnShow then
		local result = React.useMemo(function(): string
			if not state then
				return ""
			end
			local texts = {}
			for _, promptEntry in promptEntries do
				if promptEntry.identifier and promptEntry.title and promptEntry.config then
					table.insert(texts, `{promptEntry.identifier}:{promptEntry.title}`)
				end
			end
			return table.concat(texts, "|")
		end, { state, promptEntries })

		React.useEffect(function()
			if result == "" then
				return
			end
			for _, promptEntry in promptEntries do
				if promptEntry.identifier and promptEntry.title and promptEntry.config then
					reportPromptImpression(promptEntry.title, promptEntry.identifier):catch(function()
						Logger:warning("Failed to report coachmark prompt impression")
					end)
					sendModalImpressionEvent(promptEntry.identifier, promptEntry.title)
				end
			end
		end, { result })
	end

	if not state then
		return nil
	end

	local children = {}
	for _, promptEntry in promptEntries do
		if promptEntry.config == nil or promptEntry.identifier == nil or promptEntry.title == nil then
			continue
		end
		local identifier, createElement = promptEntry.identifier, React.createElement
		local configKey = surfaceConfig.configKey
		local promptEntryIdentifier = promptEntry.identifier
		local appPage = surfaceConfig.appPage
		local additionalAnalyticsData

		if FFlagPromptsActionEventLogging then
			additionalAnalyticsData = {
				promptInstanceId = if promptEntry.identifier then promptEntry.identifier else nil,
			}
		else
			additionalAnalyticsData = nil
		end

		local props2 = {
			configKey = configKey,
			identifier = promptEntryIdentifier,
			appPage = appPage,
			additionalAnalyticsData = additionalAnalyticsData,
			shouldDisplayLoading = false,
			shouldDisplayError = false,

			extraLocalProps = if FFlagPromptsCoachmarkImpressionOnShow
				then {
					onShown = function()
						reportPromptImpression(promptEntry.title, promptEntry.identifier):catch(function()
							Logger:warning("Failed to report coachmark prompt impression")
						end)
						sendModalImpressionEvent(promptEntry.identifier, promptEntry.title)
					end,
				}
				else nil,
		}

		children[identifier] = createElement(SduiFeatureEntryPoint, props2)
	end

	return React.createElement(React.Fragment, nil, children)
end

return React.memo(CoachmarkRenderer)