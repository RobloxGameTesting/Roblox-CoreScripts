local ReplicatedStorage = game:GetService("ReplicatedStorage")
local WebViewService = game:GetService("WebViewService")
local BrowserService = game:GetService("BrowserService")
local HttpService = game:GetService("HttpService")

local parent = script.Parent
local parent2 = parent.Parent
local Loggers = require(parent2.Loggers)

local ClickoutTelemetry = require(parent.ClickoutTelemetry)

local flaggedMutedError = Loggers.flaggedMutedError

local defineFastFlag = game:DefineFastFlag("LuaAppIsClickoutEnabledUniverse", false)
local defineFastFlag2 = game:DefineFastFlag("InExperienceClickoutAvoidInfiniteYield", false)
local GetFFlagEnableUnifiedWebViews = require(parent2.SharedFlags).GetFFlagEnableUnifiedWebViews

local function starterScript()
	if not defineFastFlag then
		return
	end

	if defineFastFlag2 then
		while not ReplicatedStorage:FindFirstChild("AdClickoutEvent") do
			ReplicatedStorage.ChildAdded:Wait()
		end
	end

	local adClickoutEvent = ReplicatedStorage:WaitForChild("AdClickoutEvent")

	adClickoutEvent.Event:Connect(function(url: string)
		if string.find(url, "[<>]") then
			flaggedMutedError("InExperienceClickout_InvalidURL", `AdClickoutEvent received invalid URL: {url}`)
			return
		end

		if not string.match(url, "^https://") then
			flaggedMutedError(
				"InExperienceClickout_InvalidURL",
				`AdClickoutEvent received URL with invalid scheme: {url}`
			)
			return
		end

		if #url == 0 then
			flaggedMutedError("InExperienceClickout_InvalidURL", "AdClickoutEvent received empty URL.")
			return
		end
		if #url > 512 then
			flaggedMutedError(
				"InExperienceClickout_InvalidURL",
				`AdClickoutEvent received URL exceeding max length: {url}`
			)
			return
		end

		local guid = HttpService:GenerateGUID(false)

		local windowClosedConnection
		if GetFFlagEnableUnifiedWebViews() then
			windowClosedConnection = WebViewService.OnWindowClosed:Connect(function()
				ClickoutTelemetry.logWebviewToggled(false, guid, url)
				WebViewService:CloseWindow()
				if windowClosedConnection then
					windowClosedConnection:Disconnect()
					windowClosedConnection = nil
				end
			end)
		else
			windowClosedConnection = BrowserService.BrowserWindowClosed:Connect(function()
				ClickoutTelemetry.logWebviewToggled(false, guid, url)
				if windowClosedConnection then
					windowClosedConnection:Disconnect()
					windowClosedConnection = nil
				end
			end)
		end

		ClickoutTelemetry.logWebviewToggled(true, guid, url)
		if GetFFlagEnableUnifiedWebViews() then
			WebViewService:OpenWindow(
				url,
				nil,
				true,
				nil,
				nil,
				true
			)
		else
			local success, result = pcall(function()
				return HttpService:JSONEncode({
					command = "open",
					url = url,
					visible = true,
					isGenericWebview = true,
					showDomainAsTitle = true,
				})
			end)
			if not success then
				flaggedMutedError(
					"InExperienceClickout_JSONEncodeFailed",
					`AdClickoutEvent failed to JSON encode command for URL: {url}`
				)
				return
			end
			BrowserService:SendCommand(result)
		end
	end)
end

return starterScript