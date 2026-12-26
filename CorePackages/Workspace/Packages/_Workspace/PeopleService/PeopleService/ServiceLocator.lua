local ServiceLocator = {}

local dict = {}

local function loadService(kind: string)
	local service
	if kind == "PeopleUtility" then
		service = require(script.Parent.PeopleUtility)
	elseif kind == "PeopleListStore" then
		service = require(script.Parent.PeopleListStore)
	elseif kind == "PeopleAnalyticsManager" then
		service = require(script.Parent.Analytics.PeopleAnalyticsManager)
	elseif kind == "PerUserVoiceVolumeSessionLifecycle" then
		service = require(script.Parent.Analytics.PerUserVoiceVolumeSessionLifecycle)
	elseif kind == "SettingsHubService" then
		service = require(script.Parent.Integration.SettingsHubService)
	elseif kind == "PeopleVoiceChatStore" then
		service = require(script.Parent.ButtonStores.PeopleVoiceChatStore)
	elseif kind == "PeopleBlockStatusStore" then
		service = require(script.Parent.ButtonStores.PeopleBlockStatusStore)
	elseif kind == "FriendStatusStore" then
		service = require(script.Parent.ButtonStores.FriendStatusStore)
	elseif kind == "PeopleReportAbuseMenu" then
		service = require(script.Parent.Integration.PeopleReportAbuseMenu)
	elseif kind == "PeopleBlockingModalManager" then
		service = require(script.Parent.Integration.PeopleBlockingModalManager)
	elseif kind == "Flags" then
		service = require(script.Parent.Flags)
	elseif kind == "Constants" then
		service = require(script.Parent.Constants)
	elseif kind == "FocusNavigationService" then
		service = require(script.Parent.FocusNavigationService)
	else
		error("Unknown service: " .. kind)
	end

	dict[kind] = service
	return service
end

function ServiceLocator.register(key, p)
	dict[key] = p
end

function ServiceLocator.get(key)
	if not dict[key] then
		loadService(key)
	end
	return dict[key]
end

function ServiceLocator.has(key): boolean
	return dict[key] ~= nil
end

function ServiceLocator.clear()
	dict = {}
end

return ServiceLocator