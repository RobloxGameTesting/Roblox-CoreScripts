local HttpService = game:GetService("HttpService")

local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local Signals = require(parent.Signals)
local Promise = require(parent.Promise)
local createSignal = Signals.createSignal
local createComputed = Signals.createComputed
local InternalHttpStore = require(parent.InternalHttpStore)
local createHttpStore = InternalHttpStore.createHttpStore

local mutedError = require(parent.Loggers).mutedError
local Http = require(parent.Http)
local Url = Http.Url

local getTimeoutEndTime = require(AvatarExperienceCommon.Utils.getTimeoutEndTime)

local FFlagAXTimeoutAcknowledgementGating = require(parent.AvatarExperienceFlags).FFlagAXTimeoutAcknowledgementGating

local function isAcknowledged(acknowledgedTime: string?): boolean -- 1 equivalent call inferred from this helper
	return acknowledgedTime ~= nil and acknowledgedTime ~= "" and string.sub(acknowledgedTime, 1, 5) ~= "0001-"
end

local function getRequiresAcknowledgement(timeoutAction): boolean -- 1 equivalent call inferred from this helper
	return timeoutAction ~= nil
		and timeoutAction.acknowledgeable == true
		and not isAcknowledged(timeoutAction.acknowledgedTime) -- inferred equivalent call
end

local function getEndDateTime(p)
	local timeoutEndTime = getTimeoutEndTime(
		if p.details then p.details.endDate else nil,
		if p.timeoutAction then p.timeoutAction.endTime else nil
	)
	if not timeoutEndTime then
		return nil
	end

	local success, result = pcall(function()
		return DateTime.fromIsoDate(timeoutEndTime)
	end)

	return if success then result else nil
end

local function createTimeoutStatusStore()
	local signal, fn = createSignal({
		isTimedOut = false,
		featureName = nil,
		access = nil,
		timeoutAction = nil,
		details = nil,
		error = nil,
	})

	local flag = false
	local flag2 = false
	local httpStore = createHttpStore()
	local effect
	local effect2

	local resolves = {}
	local count = 0

	local function extractTimeoutAction(result, featureName: string)
		if not result.features then
			return nil
		end
		for _, feature in result.features do
			if feature.featureName == featureName and feature.v2Recourses and #feature.v2Recourses > 0 then
				local v2Recourse = feature.v2Recourses[1]
				if v2Recourse and #v2Recourse > 0 then
					local entry = v2Recourse[1]
					if entry.timeoutActions and #entry.timeoutActions > 0 then
						return entry.timeoutActions[1]
					end
				end
			end
		end

		return nil
	end

	local clearStatus
	local refreshStatus

	local effect3 = Signals.createEffect(function(p)
		local result = signal(p)

		local v = if result.details and result.details.endDate
			then result.details.endDate
			elseif result.timeoutAction and result.timeoutAction.endTime then result.timeoutAction.endTime
			else nil

		if not v or v == "" then
			return
		end

		local success, result2 = pcall(function()
			return DateTime.fromIsoDate(v)
		end)

		if not success or not result2 then
			return
		end

		local now = DateTime.now()
		local duration = result2.UnixTimestamp - now.UnixTimestamp

		if FFlagAXTimeoutAcknowledgementGating and result.requiresAcknowledgement then
			local unixTimestampMillisDifference = result2.UnixTimestampMillis - now.UnixTimestampMillis
			if unixTimestampMillisDifference <= 0 then
				return
			end

			local thread = task.delay(
				unixTimestampMillisDifference / 1000 + 1,
				function()
					refreshStatus(result.featureName)
				end
			)

			return function()
				task.cancel(thread)
			end
		end

		if duration <= 0 then
			clearStatus()
			return
		end

		local thread = task.delay(duration, function()
			clearStatus()
		end)

		return function()
			if thread then
				task.cancel(thread)
			end
		end
	end)

	local function fetchTimeoutDetails(featureVector: string, callback)
		if flag2 then
			callback()
			return
		end

		flag2 = true

		local url = string.format("%sv1/not-approved?abuseVector=%s", Url.USER_MODERATION_URL, featureVector)

		local fetched = httpStore.fetch("TimeoutDetails_" .. featureVector, {
			Url = url,
			Method = "GET",
		})

		if effect2 then
			effect2()
		end

		local function complete() -- 3 equivalent calls inferred from this helper
			flag2 = false
			callback()
		end

		effect2 = Signals.createEffect(function(p)
			local result = fetched(p)
			if result.status == "Success" then
				local body = result.response.Body
				local success, result2 = pcall(function()
					return HttpService:JSONDecode(body)
				end)

				if success and result2 then
					local result3 = signal(p)

					fn({
						isTimedOut = result3.isTimedOut,
						featureName = result3.featureName,
						access = result3.access,
						timeoutAction = result3.timeoutAction,
						details = result2,
						error = nil,
						requiresAcknowledgement =
							if FFlagAXTimeoutAcknowledgementGating then result3.requiresAcknowledgement else nil,
					})
					complete() -- inferred equivalent call
					return
				end

				mutedError("Failed to decode timeout details JSON response")
				local result3 = signal(p)
				fn({
					isTimedOut = result3.isTimedOut,
					featureName = result3.featureName,
					access = result3.access,
					timeoutAction = result3.timeoutAction,
					details = nil,
					error = "Failed to decode timeout details",
					requiresAcknowledgement =
						if FFlagAXTimeoutAcknowledgementGating then result3.requiresAcknowledgement else nil,
				})
				complete() -- inferred equivalent call
			elseif result.status == "Failed" then
				mutedError("Failed to fetch timeout details")
				local result2 = signal(p)
				fn({
					isTimedOut = result2.isTimedOut,
					featureName = result2.featureName,
					access = result2.access,
					timeoutAction = result2.timeoutAction,
					details = nil,
					error = "Failed to fetch timeout details",
					requiresAcknowledgement =
						if FFlagAXTimeoutAcknowledgementGating then result2.requiresAcknowledgement else nil,
				})
				complete() -- inferred equivalent call
			end
		end)
	end

	local function resolvePendingFetches()
		local result = signal(false)
		for _, resolve in resolves do
			resolve(result)
		end
		resolves = {}
	end

	local function doFetchStatus(value: string?, nameSpace: string?, flag3: boolean?, callback)
		if flag and (not FFlagAXTimeoutAcknowledgementGating or not flag3) then
			return
		end

		flag = true

		local featureName = value or "AvatarChange"
		local v = {
			featureNames = featureName,
			nameSpace = nameSpace or "avatar_marketplace/AvatarMarketPlace",
		}

		local url = string.format("%saccess-management/v1/feature-access?%s", Url.APIS_URL, Url:makeQueryString(v))

		local text = "TimeoutStatus_" .. featureName
		if FFlagAXTimeoutAcknowledgementGating and flag3 then
			count += 1
			text ..= "_" .. tostring(count)

			if effect2 then
				effect2()
				effect2 = nil
			end
			flag2 = false
		end

		local fetched = httpStore.fetch(text, {
			Url = url,
			Method = "GET",
		})

		if effect then
			effect()
		end

		local function complete() -- 5 equivalent calls inferred from this helper
			resolvePendingFetches()
		end

		local function settle(flag: boolean) -- 3 equivalent calls inferred from this helper
			if callback then
				callback(flag)
			end
		end

		local function keepStatusWithError(err: string)
			local result = signal(false)
			fn({
				isTimedOut = result.isTimedOut,
				featureName = result.featureName or featureName,
				access = result.access,
				timeoutAction = result.timeoutAction,
				details = result.details,
				error = err,
				requiresAcknowledgement = result.requiresAcknowledgement,
			})
		end

		effect = Signals.createEffect(function(p)
			local result = fetched(p)
			if result.status == "Success" then
				local body = result.response.Body
				local success, result2 = pcall(function()
					return HttpService:JSONDecode(body)
				end)

				if success and result2 then
					local timeoutAction = extractTimeoutAction(result2, featureName)
					local isTimedOut = timeoutAction ~= nil

					local access
					if result2.features then
						for _, feature in result2.features do
							if feature.featureName == featureName then
								access = feature.access
								break
							end
						end
					end

					fn({
						isTimedOut = isTimedOut,
						featureName = featureName,
						access = access,
						timeoutAction = timeoutAction,
						details = nil,
						error = nil,
						requiresAcknowledgement = if FFlagAXTimeoutAcknowledgementGating
							then getRequiresAcknowledgement(timeoutAction) -- inferred equivalent call
							else nil,
					})

					flag = false
					if FFlagAXTimeoutAcknowledgementGating then
						settle(true) -- inferred equivalent call
					end

					if isTimedOut and timeoutAction then
						local featureVector = timeoutAction.featureVector or "avatar_change"
						fetchTimeoutDetails(featureVector, complete)
					else
						complete() -- inferred equivalent call
					end

					return
				end

				mutedError("Failed to decode timeout status JSON response")
				if FFlagAXTimeoutAcknowledgementGating then
					keepStatusWithError("Failed to decode timeout status")
					flag = false
					complete() -- inferred equivalent call
					settle(false) -- inferred equivalent call
				else
					fn({
						isTimedOut = false,
						featureName = featureName,
						access = nil,
						timeoutAction = nil,
						details = nil,
						error = "Failed to decode timeout status",
					})
					flag = false
					complete() -- inferred equivalent call
				end
			elseif result.status == "Failed" then
				mutedError("Failed to fetch timeout status")
				if FFlagAXTimeoutAcknowledgementGating then
					keepStatusWithError("Failed to fetch timeout status")
					flag = false
					complete() -- inferred equivalent call
					settle(false) -- inferred equivalent call
				else
					fn({
						isTimedOut = false,
						featureName = featureName,
						access = nil,
						timeoutAction = nil,
						details = nil,
						error = "Failed to fetch timeout status",
					})
					flag = false
					complete() -- inferred equivalent call
				end
			end
		end)
	end

	local function fetchStatus(value: string?, nameSpace: string?)
		doFetchStatus(value, nameSpace)
	end

	local function fetchStatusAsync(value: string?, nameSpace: string?)
		return Promise.new(function(resolve)
			table.insert(resolves, resolve)
			doFetchStatus(value, nameSpace)
		end)
	end

	refreshStatus = function(featureName: string?, nameSpace: string?)
		local count = 3
		local function attempt() -- 1 equivalent call inferred from this helper
			doFetchStatus(featureName, nameSpace, true, function(flag)
				if not flag and count > 0 then
					count -= 1

					task.defer(attempt)
				end
			end)
		end
		attempt() -- inferred equivalent call
	end

	local computed = createComputed(function(p)
		return signal(p).isTimedOut
	end)

	local computed2 = createComputed(function(p)
		return signal(p).details
	end)

	local function setStatusAction(statusAction)
		fn(statusAction)
	end

	clearStatus = function()
		if effect2 then
			effect2()
			effect2 = nil
		end
		if effect then
			effect()
			effect = nil
		end
		flag2 = false
		flag = false

		fn({
			isTimedOut = false,
			featureName = nil,
			access = nil,
			timeoutAction = nil,
			details = nil,
			error = nil,
		})
		resolvePendingFetches()
	end

	local function clearStatusIfServed(): boolean
		local result = signal(false)
		local endDateTime = getEndDateTime(result)

		if
			not result.isTimedOut
			or not endDateTime
			or endDateTime.UnixTimestampMillis > DateTime.now().UnixTimestampMillis
		then
			return false
		end

		clearStatus()
		return true
	end

	return {
		getStatus = signal,
		getIsTimedOut = computed,
		getTimeoutDetails = computed2,
		fetchStatus = fetchStatus,
		fetchStatusAsync = fetchStatusAsync,
		refreshStatus = refreshStatus,
		setStatus = setStatusAction,
		clearStatus = clearStatus,
		clearStatusIfServed = clearStatusIfServed,
		effectDispose = effect3,
	}
end

return createTimeoutStatusStore