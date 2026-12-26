local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local parent = FriendsLanding.Parent

local dependencies = require(FriendsLanding.dependencies)
local EnumScreens = require(FriendsLanding.EnumScreens)
local AppPage = require(parent.RobloxAppEnums).AppPage
local llama = dependencies.llama
local tutils = dependencies.tutils
local ButtonClickEvents = require(script.Parent.ButtonClickEvents)
local ImpressionEvents = require(script.Parent.ImpressionEvents)
local NavigatedFromPagesEnum = require(script.Parent.NavigatedFromPagesEnum)
local ShowMoreSectionTypeEnum = require(FriendsLanding.Enums.ShowMoreSectionTypeEnum)
local Logger = require(script.Parent.Logger)

local FriendsLandingAnalytics = {}
FriendsLandingAnalytics.__index = FriendsLandingAnalytics

FriendsLandingAnalytics.DiagCounters = {
	UserLoadedPage = game:DefineFastString("FriendsLandingUserLoadedPageCounter", "FriendsLandingUserLoadedPage"),
	ShowMoreButtonPressedFriends = game:DefineFastString(
		"ShowMoreButtonPressedFriends",
		"ShowMoreButtonPressedFriends"
	),
	ShowMoreButtonPressedFriendRequests = game:DefineFastString(
		"ShowMoreButtonPressedFriendRequests",
		"ShowMoreButtonPressedFriendRequests"
	),
}

FriendsLandingAnalytics.Navigation = {
	[EnumScreens.AddFriends] = game:DefineFastString(
		"FriendsLandingNavigationAddFriendsCounter",
		"FriendsLandingNavigationAddFriends"
	),
	[EnumScreens.ViewUserProfile] = game:DefineFastString(
		"FriendsLandingNavigationViewUserProfileCounter",
		"FriendsLandingNavigationViewUserProfile"
	),
	[EnumScreens.GameDetailsPeekView] = game:DefineFastString(
		"FriendsLandingNavigationGameDetailsPeekViewCounter",
		"FriendsLandingNavigationGameDetailsPeekView"
	),
	[EnumScreens.SearchFriends] = game:DefineFastString(
		"FriendsLandingSearchFriendsCounter",
		"FriendsLandingSearchFriends"
	),
}

FriendsLandingAnalytics.Navigation[AppPage.Home] = game:DefineFastString(
	"AddFriendsHomeEntryCounter",
	"AddFriendsHomeEntry"
)

FriendsLandingAnalytics.Navigation.ViewUserProfileAddFriends = game:DefineFastString(
	"FriendsLandingViewUserProfileAddFriendsCounter",
	"FriendsLandingViewUserProfileAddFriends"
)

FriendsLandingAnalytics.Navigation.ConnectWithFriends = game:DefineFastString(
	"AddFriendsConnectWithFriendsCounter",
	"AddFriendsConnectWithFriends"
)

FriendsLandingAnalytics.DiagStats = {
	LoadingPageTime = game:DefineFastString("FriendsLandingLoadingPageTimeStats", "FriendsLandingLoadingPageTime"),
	MountingPageTime = game:DefineFastString("FriendsLandingMountingPageTimeStats", "FriendsLandingMountingPageTime"),
}

FriendsLandingAnalytics.BASE_CONTEXT = "friendsLanding"

function FriendsLandingAnalytics.new(p, localUserId, getLoadingTimeInfo)
	assert(localUserId, "FriendsLanding must be passed the ID of the local user")

	local self = {
		_diagImpl = p.Diag,
		_eventStreamImpl = p.EventStream,
		localUserId = localUserId,
		_getLoadingTimeInfo = getLoadingTimeInfo,
		_reportedPagePerformanceOnce = {},
	}
	setmetatable(self, FriendsLandingAnalytics)

	return self
end

function FriendsLandingAnalytics:navigate(key)
	Logger:info("navigate to {}", key)
	local entry = FriendsLandingAnalytics.Navigation[key]
	if entry then
		self._diagImpl:reportCounter(entry, 1)
	else
		Logger:error("Error from navigate: Invalid destination '{}'", key)
	end
end

function FriendsLandingAnalytics:buttonClick(object, options)
	assert(ButtonClickEvents.isEnumValue(object), "invalid button name used")
	Logger:info("eventName: buttonClick btn: {}{}", object, self:_toStringAdditionalArgs(options))

	local v = self.BASE_CONTEXT
	if options and options.contextOverride then
		v = options.contextOverride
	end

	options = llama.Dictionary.join(options or {}, {
		btn = object:rawValue(),
		uid = self.localUserId,
		contextOverride = llama.None,
	})
	self._eventStreamImpl:setRBXEventStream(v, "buttonClick", options)

	local v2
	if object == ButtonClickEvents.LoadMoreUsers then
		if options.sectionType == ShowMoreSectionTypeEnum.FriendRequests then
			v2 = FriendsLandingAnalytics.DiagCounters.ShowMoreButtonPressedFriendRequests
		elseif options.sectionType == ShowMoreSectionTypeEnum.Friends then
			v2 = FriendsLandingAnalytics.DiagCounters.ShowMoreButtonPressedFriends
		end
	end
	if v2 then
		self._diagImpl:reportCounter(v2, 1)
	end
end

function FriendsLandingAnalytics:_toStringAdditionalArgs(options)
	if not options then
		return ""
	end

	local text = string.gsub(" args: " .. tutils.toString(options), "%s+", " ")
	return text
end

function FriendsLandingAnalytics:pageLoaded()
	Logger:info("pageLoaded")
	local userLoadedPage = FriendsLandingAnalytics.DiagCounters.UserLoadedPage
	self._diagImpl:reportCounter(userLoadedPage, 1)
end

function FriendsLandingAnalytics:pageLoadedWithArgs(p, p2)
	self._eventStreamImpl:setRBXEventStream(p or self.BASE_CONTEXT, "luaPageLoad", p2)
end

function FriendsLandingAnalytics:_pagePerformanceReport(pageTime, p, p2: number?)
	local v = p2 or os.clock()
	local loadingTimeInfo = self._getLoadingTimeInfo and self._getLoadingTimeInfo() or {}
	local startPage = loadingTimeInfo.startPage
	local startTime = loadingTimeInfo.startTime

	if not NavigatedFromPagesEnum.fromRawValue(startPage) or type(startTime) ~= "number" then
		Logger:warning("Cannot report loading time: incorrect startPage or startTime")
		return
	end

	local loadingTime = (v - startTime) * 1000
	local startPage2 = NavigatedFromPagesEnum[startPage].rawValue()
	local text = pageTime .. "_" .. startPage2

	local v2 = {
		startPage = startPage2,
		loadingTime = loadingTime,
		uid = self.localUserId,
	}

	Logger:info("pageLoaded in " .. loadingTime .. "ms")
	self._diagImpl:reportStats(text, loadingTime)
	self._eventStreamImpl:setRBXEventStream(self.BASE_CONTEXT, p, v2)
end

function FriendsLandingAnalytics:_reportPagePerformanceOnceCheck(key): boolean
	if self._reportedPagePerformanceOnce[key] then
		return true
	end
	self._reportedPagePerformanceOnce[key] = true
	return false
end

function FriendsLandingAnalytics:pageMountingTimeReport(p)
	if self:_reportPagePerformanceOnceCheck("pageMountingTime") then
		return
	end
	self:_pagePerformanceReport(FriendsLandingAnalytics.DiagStats.MountingPageTime, "pageMountingTime", p)
end

function FriendsLandingAnalytics:pageLoadingTimeReport(p)
	if self:_reportPagePerformanceOnceCheck("pageLoadingTime") then
		return
	end
	self:_pagePerformanceReport(FriendsLandingAnalytics.DiagStats.LoadingPageTime, "pageLoadingTime", p)
end

function FriendsLandingAnalytics:reportAddFriendsEntrypoint(key, p)
	assert(FriendsLandingAnalytics.Navigation[key] ~= nil, "invalid screen")
	if key == AppPage.Home then
		self._eventStreamImpl:setRBXEventStream("addUniversalFriends", "buttonClick", {
			btn = "LegacyAddFriendsButton",
			absolutePosition = 1,
			showContactImporterModal = if p then p.showContactImporterModal else nil,
		})
	end
	self._diagImpl:reportCounter(FriendsLandingAnalytics.Navigation[key], 1)
end

function FriendsLandingAnalytics:impressionEvent(object, p)
	assert(ImpressionEvents.isEnumValue(object), "invalid impression name used")

	self._eventStreamImpl:setRBXEventStream("addUniversalFriends", object:rawValue(), p)
	self._diagImpl:reportCounter(object:rawValue(), 1)
end

return FriendsLandingAnalytics