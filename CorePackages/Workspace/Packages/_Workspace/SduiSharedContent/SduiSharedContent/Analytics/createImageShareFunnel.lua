local HttpService = game:GetService("HttpService")

local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiPageAnalytics = SduiSharedUtilities.SduiPageAnalytics
local defineFastInt = game:DefineFastInt("SduiImageShareFunnelHundredthsPercent", 10000)

local random = Random.new()

local function toElapsedMs(a: number, b: number): number -- 2 equivalent calls inferred from this helper
	return math.max(math.floor((b - a) * 1000 + 0.5), 0)
end

local function createImageShareFunnel(data)
	local v = if data.rollSample then data.rollSample() else random:NextInteger(1, 10000)
	local flag = v <= defineFastInt
	local clock = data.clock or os.clock
	local result = clock()
	local shareFlowId = HttpService:GenerateGUID(false)
	local linkStatus = "Pending"
	local linkElapsedMs
	local flag2 = false

	local function send(step, options)
		if flag2 or not flag then
			return
		end
		local options2 = options or {}

		pcall(SduiPageAnalytics.sendImageShareFunnelEvent, {
			shareFlowId = shareFlowId,
			step = step,
			elapsedMs = toElapsedMs(result, clock()), -- inferred equivalent call
			configKey = data.configKey,
			template = data.template,
			linkType = data.linkType,
			imagesLoaded = options2.imagesLoaded,
			shareType = options2.shareType,
			hasLink = options2.hasLink,
			linkStatus = options2.linkStatus,
			linkElapsedMs = options2.linkElapsedMs,
			failureReason = options2.failureReason,
		})
	end

	send("ButtonClicked")

	return {
		shareFlowId = shareFlowId,
		cardLoaded = function(imagesLoaded: boolean)
			send("CardLoaded", { imagesLoaded = imagesLoaded })
		end,
		screenshotCaptured = function()
			send("ScreenshotCaptured")
		end,
		linkSettled = function(p)
			if linkStatus ~= "Pending" then
				return
			end
			linkStatus = p
			linkElapsedMs = toElapsedMs(result, clock()) -- inferred equivalent call
		end,
		shareSheetRequested = function(shareType, hasLink: boolean, failureReason)
			send("ShareSheetRequested", {
				shareType = shareType,
				hasLink = hasLink,
				linkStatus = linkStatus,
				linkElapsedMs = linkElapsedMs,
				failureReason = failureReason,
			})
			flag2 = true
		end,
		aborted = function(failureReason)
			send("Aborted", {
				linkStatus = linkStatus,
				linkElapsedMs = linkElapsedMs,
				failureReason = failureReason,
			})
			flag2 = true
		end,
	}
end

return createImageShareFunnel