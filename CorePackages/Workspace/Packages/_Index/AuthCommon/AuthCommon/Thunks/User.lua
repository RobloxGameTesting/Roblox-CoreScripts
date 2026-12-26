local AuthCommon = script:FindFirstAncestor("AuthCommon")

local AppStorageService = game:GetService("AppStorageService")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")

local parent = AuthCommon.Parent
local AuthLocalStorageKeys = require(AuthCommon.Enums.AuthLocalStorageKeys)
local Logger = require(parent.Loggers).Logger

local FFlagEnableBlackbirdCheck = require(parent.SharedFlags).FFlagEnableBlackbirdCheck
local hasRobloxSubscriptionStorageKey = game:GetEngineFeature("HasRobloxSubscriptionStorageKey")

local User = {}
User.__index = User

function User.new(
	userId: number,
	username: string,
	membershipType: number,
	isUnder13: boolean,
	countryCode: string?,
	displayName: string?,
	hasRobloxSubscription: boolean?
)
	local self = {
		userId = userId,
		username = username,
		displayName = displayName or nil,
		membershipType = membershipType,
		isUnder13 = isUnder13,
		countryCode = countryCode,
		hasRobloxSubscription = hasRobloxSubscription,
	}

	setmetatable(self, User)
	return self
end

function User.fromRequest(p)
	local hasRobloxSubscription
	if FFlagEnableBlackbirdCheck then
		hasRobloxSubscription = p.responseBody.HasRobloxSubscription == true
	end

	return User.new(
		p.responseBody.UserId,
		p.responseBody.Username,
		tonumber(p.responseBody.MembershipType),
		p.responseBody.AgeBracket == 1,
		p.responseBody.CountryCode,
		p.responseBody.DisplayName or nil,
		hasRobloxSubscription
	)
end

function User.fromUserInfoRequest(p)
	local membershipType = if p.responseBody.isPremium then 4 else 0

	local hasRobloxSubscription
	if FFlagEnableBlackbirdCheck then
		hasRobloxSubscription = p.responseBody.hasRobloxSubscription == true
	end

	return User.new(
		p.responseBody.id,
		p.responseBody.name,
		membershipType,
		p.responseBody.ageBracket == 1,
		p.responseBody.countryCode,
		p.responseBody.displayName or nil,
		hasRobloxSubscription
	)
end

function User.fromLocalStorage()
	local isTrue
	if FFlagEnableBlackbirdCheck and hasRobloxSubscriptionStorageKey then
		local success, result = pcall(function()
			return AppStorageService:GetItem(AuthLocalStorageKeys.HasRobloxSubscription)
		end)
		if success then
			isTrue = result == "true"
		else
			Logger:warning("Failed to read HasRobloxSubscription from local storage: {}", tostring(result))
		end
	end
	return User.new(
		tonumber(AppStorageService:GetItem(AuthLocalStorageKeys.UserId)) or -1,
		AppStorageService:GetItem(AuthLocalStorageKeys.Username),
		tonumber(AppStorageService:GetItem(AuthLocalStorageKeys.Membership)) or 0,
		AppStorageService:GetItem(AuthLocalStorageKeys.IsUnder13) == "true",
		AppStorageService:GetItem(AuthLocalStorageKeys.CountryCode) or nil,
		AppStorageService:GetItem(AuthLocalStorageKeys.DisplayName) or nil,
		isTrue
	)
end

function User.clearLocalStorage()
	AppStorageService:SetItem(AuthLocalStorageKeys.UserId, "-1")
	AppStorageService:SetItem(AuthLocalStorageKeys.Username, "")
	AppStorageService:SetItem(AuthLocalStorageKeys.Membership, "")
	AppStorageService:SetItem(AuthLocalStorageKeys.IsUnder13, "")
	AppStorageService:SetItem(AuthLocalStorageKeys.DisplayName, "")
	AppStorageService:SetItem(AuthLocalStorageKeys.CountryCode, "")
	if FFlagEnableBlackbirdCheck and hasRobloxSubscriptionStorageKey then
		local success, result = pcall(function()
			AppStorageService:SetItem(AuthLocalStorageKeys.HasRobloxSubscription, "")
		end)
		if not success then
			Logger:warning("Failed to clear HasRobloxSubscription from local storage: {}", tostring(result))
		end
	end
	AppStorageService:Flush()
end

function User:setToLocalPlayer()
	if FFlagEnableBlackbirdCheck and self.hasRobloxSubscription ~= nil then
		Players:SetLocalPlayerInfo(
			self.userId,
			self.username,
			self.displayName or "",
			self.membershipType,
			self.isUnder13,
			self.hasRobloxSubscription
		)
	else
		Players:SetLocalPlayerInfo(
			self.userId,
			self.username,
			self.displayName or "",
			self.membershipType,
			self.isUnder13
		)
	end
end

function User:setToLocalStorage()
	AppStorageService:SetItem(AuthLocalStorageKeys.UserId, tostring(self.userId))
	AppStorageService:SetItem(AuthLocalStorageKeys.Username, self.username)
	AppStorageService:SetItem(AuthLocalStorageKeys.Membership, tostring(self.membershipType))
	AppStorageService:SetItem(AuthLocalStorageKeys.IsUnder13, tostring(self.isUnder13))
	AppStorageService:SetItem(AuthLocalStorageKeys.DisplayName, tostring(self.displayName))
	AppStorageService:SetItem(AuthLocalStorageKeys.CountryCode, tostring(self.countryCode))
	if FFlagEnableBlackbirdCheck and hasRobloxSubscriptionStorageKey then
		local success, result = pcall(function()
			AppStorageService:SetItem(
				AuthLocalStorageKeys.HasRobloxSubscription,
				tostring(self.hasRobloxSubscription == true)
			)
		end)
		if not success then
			Logger:warning("Failed to save HasRobloxSubscription to local storage: {}", tostring(result))
		end
	end
	AppStorageService:Flush()
end

function User:isSame(b): boolean
	return self.userId == b.userId
end

function User:isEqual(b): boolean
	return self.userId == b.userId
		and self.username == b.username
		and self.membershipType == b.membershipType
		and self.isUnder13 == b.isUnder13
		and self.displayName == b.displayName
		and self.countryCode == b.countryCode
		and (not FFlagEnableBlackbirdCheck or self.hasRobloxSubscription == b.hasRobloxSubscription)
end

function User:toString()
	local text = string.format(
		"userId:%s, username:%s, membershipType:%s, isUnder13:%s, countryCode:%s",
		tostring(self.userId),
		self.username,
		tostring(self.membershipType),
		tostring(self.isUnder13),
		tostring(self.countryCode)
	)
	if FFlagEnableBlackbirdCheck then
		text ..= string.format(", hasRobloxSubscription:%s", tostring(self.hasRobloxSubscription))
	end
	return text
end

function User:toJsonData(): string
	local value = {
		userId = self.userId,
		username = self.username,
		displayName = self.displayName or nil,
		membershipType = self.membershipType,
		isUnder13 = self.isUnder13,
		countryCode = self.countryCode,
	}
	if FFlagEnableBlackbirdCheck then
		value.hasRobloxSubscription = self.hasRobloxSubscription
	end
	return HttpService:JSONEncode(value)
end

return User