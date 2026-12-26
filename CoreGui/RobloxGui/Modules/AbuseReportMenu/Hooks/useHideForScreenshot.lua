local RunService = game:GetService("RunService")
local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")
local React = require(CorePackages.Packages.React)

local defineFastInt = game:DefineFastInt("AbuseReportMenuScreenshotReduceMotionWaitFrames", 20)
local defineFastInt2 = game:DefineFastInt("AbuseReportMenuScreenshotWaitFrames", 10)
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagIEMTabFocusNav = SharedFlags.FFlagIEMTabFocusNav

local UserGameSettings = UserSettings():GetService("UserGameSettings")

local function fn() -- 1 equivalent call inferred from this helper
	if UserGameSettings.ReducedMotion then
		return defineFastInt
	end
	return defineFastInt2
end

local function fn2() -- 1 equivalent call inferred from this helper
	if UserGameSettings.ReducedMotion then
		return defineFastInt / 60
	end
	return defineFastInt2 / 60
end

local function useHideForScreenshot(flag, p, callback, callback2, callback3, callback4)
	local state, setState = React.useState(false)
	local ref = if FFlagIEMTabFocusNav then React.useRef(nil) else nil
	React.useEffect(function()
		if p then
			if state then
				if FFlagIEMTabFocusNav and ref.current and ref.current:IsDescendantOf(game) then
					GuiService.SelectedCoreObject = ref.current
					ref.current = nil
				end
				setState(false)
			elseif flag then
				if FFlagIEMTabFocusNav then
					ref.current = GuiService.SelectedCoreObject
				end
				setState(true)
				callback()

				local heartbeatConnection
				local count = 0
				local count2 = 0
				local heartbeatConnection2

				local startTime = os.clock()

				heartbeatConnection = RunService.Heartbeat:Connect(function()
					if count == 1 then
						callback3()
						heartbeatConnection:Disconnect()
						return
					end

					count += 1
				end)

				heartbeatConnection2 = RunService.Heartbeat:Connect(function()
					if os.clock() - startTime >= fn2() and count2 >= fn() then -- inferred equivalent call
						heartbeatConnection2:Disconnect()
						callback2()
						return
					end

					count2 += 1
				end)
			end
		elseif not state then
			callback4()
		end
	end, { p })
end

return useHideForScreenshot