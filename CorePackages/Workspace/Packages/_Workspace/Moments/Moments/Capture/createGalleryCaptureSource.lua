local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local SharedFlags = require(parent.SharedFlags)
local Signals = require(parent.Signals)

local FFlagMomentsCreationEntryOutcome = require(Moments.Flags.FFlagMomentsCreationEntryOutcome)
local MomentsCommon = require(parent.MomentsCommon)
local FFlagMomentsCreationGalleryExitAnalytics = MomentsCommon.Flags.FFlagMomentsCreationGalleryExitAnalytics

local FFlagMyStatsMediaSelector = SharedFlags.FFlagMyStatsMediaSelector

local function isCaptureEligible(sound): boolean -- 1 equivalent call inferred from this helper
	if sound.CaptureType == Enum.CaptureType.Video and sound.TimeLength ~= nil and sound.TimeLength < 1 then
		return false
	end
	return true
end

local function createGalleryCaptureSource(p, callback, options)
	local v = p or game:GetService("CaptureService")
	local options2 = options or {}

	local signal, fn = Signals.createSignal({})
	local signal2, fn2 = Signals.createSignal(false)
	local signal3, fn3
	if FFlagMomentsCreationGalleryExitAnalytics then
		signal3, fn3 = Signals.createSignal(0)
	end

	local v2

	local function appendCurrentPage()
		local clone = table.clone(signal(false))
		for _, sound in v2:GetCurrentPage() do
			if isCaptureEligible(sound) then -- inferred equivalent call
				table.insert(clone, sound)
			end
		end
		fn(clone)
		if FFlagMomentsCreationGalleryExitAnalytics and signal3 ~= nil and fn3 ~= nil then
			fn3(signal3(false) + #v2:GetCurrentPage())
		end
		fn2(v2.IsFinished == true)
	end

	local function fetchInitial() -- 1 equivalent call inferred from this helper
		task.spawn(function()
			local success, result = pcall(function()
				local capturesFromGalleryAsync, v3 = v:ReadCapturesFromGalleryAsync(
					if FFlagMyStatsMediaSelector then options2 else {},
					true
				)
				v2 = v3
				return capturesFromGalleryAsync
			end)

			if not success or v2 == nil or result ~= Enum.ReadCapturesFromGalleryResult.Success then
				v2 = nil
				fn2(true)
				if callback ~= nil then
					callback(
						{},
						false,
						if FFlagMomentsCreationEntryOutcome then success and result == Enum.ReadCapturesFromGalleryResult.NeedPermission and "permission_denied" or "read_error" else nil
					)
				end

				return
			end
			appendCurrentPage()
			if callback ~= nil then
				callback(
					signal(false),
					true,
					nil,
					if FFlagMomentsCreationGalleryExitAnalytics and signal3 ~= nil then signal3(false) else nil
				)
			end
		end)
	end

	local function fetchMore()
		if v2 == nil or v2.IsFinished == true then
			return
		end
		task.spawn(function()
			local success = pcall(function()
				v2:AdvanceToNextPageAsync()
			end)
			if not success then
				return
			end
			appendCurrentPage()
		end)
	end

	fetchInitial() -- inferred equivalent call

	return {
		getCaptures = signal,
		getIsFinished = signal2,
		getTotalCaptureCount = signal3,
		fetchMore = fetchMore,
	}
end

return createGalleryCaptureSource