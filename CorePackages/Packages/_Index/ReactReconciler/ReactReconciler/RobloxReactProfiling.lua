-- 10 of 10 functions are the same as in ReactReconciler 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local Packages = script.Parent.Parent
local getComponentName = require(Packages.Shared).getComponentName
local ReactWorkTags = require(script.Parent.ReactWorkTags)

local ReactInternalTypes = require(script.Parent.ReactInternalTypes)

local loadedFlag, ReactMicroprofilerLevel = pcall(function()
	return game:DefineFastInt("ReactMicroprofilerLevel5", 0)
end)
if not loadedFlag then
	ReactMicroprofilerLevel = 0
end

function noop(...) end

local enableRootSampling = false
local timerSamplingCallback

local numActiveProfilesInFrame = 0

if ReactMicroprofilerLevel >= 5 then
	game:GetService("RunService").Heartbeat:Connect(function()
		numActiveProfilesInFrame = 0
	end)
end

local microprofiler = if ReactMicroprofilerLevel >= 5
	then {
		profilebegin = function(...)
			debug.profilebegin(...)
			numActiveProfilesInFrame += 1
		end,
		profileend = function()
			if numActiveProfilesInFrame > 0 then
				debug.profileend()
				numActiveProfilesInFrame -= 1
			end
		end,
	}
	else {
		profilebegin = noop,
		profileend = noop,
	}

function startTimerSampling(timerSamplingCallbackFn)
	if enableRootSampling then
		warn("RobloxReactProfiling Timer Sampling already running.")
	end
	enableRootSampling = true
	timerSamplingCallback = timerSamplingCallbackFn
end

function endTimerSampling()
	enableRootSampling = false
	timerSamplingCallback = nil
end

function getFirstStringKey(memoizedProps)
	for key, _ in memoizedProps do
		if type(key) == "string" then
			return key
		end
	end
	return nil
end

function startTimer(marker)
	if enableRootSampling then
		marker.startTime = os.clock()
	end
end
function endTimer(marker)
	if enableRootSampling then
		marker.endTime = os.clock()
		if timerSamplingCallback then
			timerSamplingCallback(marker)
		end
	end
end

function profileRootBeforeUnitOfWork(root)
	local rootFiber = root.current
	local profileId

	if rootFiber then
		if rootFiber.memoizedProps then
			profileId = getFirstStringKey(rootFiber.memoizedProps)
		end

		if profileId == nil and rootFiber.stateNode and rootFiber.stateNode.containerInfo then
			profileId = rootFiber.stateNode.containerInfo.Name
		end
	end

	if profileId == "Folder" and rootFiber.child then
		local fiber = rootFiber.child
		local folderProfileId
		if fiber.memoizedProps then
			folderProfileId = getFirstStringKey(fiber.memoizedProps)
		end

		if folderProfileId == nil and fiber.stateNode and fiber.stateNode.containerInfo then
			folderProfileId = fiber.stateNode.containerInfo.Name
		end
		if folderProfileId ~= nil then
			profileId = folderProfileId
		end
	end

	if profileId ~= nil then
		local marker = {
			id = profileId,
			startTime = 0,
			endTime = 0,
		}
		startTimer(marker)
		microprofiler.profilebegin(profileId)
		return marker
	end

	return nil
end

function profileRootAfterYielding(marker)
	if marker then
		endTimer(marker)
		microprofiler.profileend()
	end
end

function profileUnitOfWorkBefore(unitOfWork): boolean
	local profileId = getComponentName(unitOfWork.type)

	if unitOfWork.key then
		profileId = tostring(unitOfWork.key) .. "=" .. (profileId or "?")
	end

	local rootName
	if
		unitOfWork.stateNode
		and (unitOfWork.tag == ReactWorkTags.HostComponent or unitOfWork.tag == ReactWorkTags.HostText)
	then
		local layerCollector = unitOfWork.stateNode:FindFirstAncestorWhichIsA("LayerCollector")
		if layerCollector then
			rootName = "[" .. layerCollector:GetFullName() .. "] "
		end
	end

	if rootName then
		profileId = rootName .. " : " .. (profileId or "?")
	end

	if profileId ~= nil then
		microprofiler.profilebegin(profileId)
		return true
	end

	return false
end

function profileUnitOfWorkAfter(profileRunning: boolean)
	if profileRunning then
		microprofiler.profileend()
	end
end

function profileCommitBefore()
	microprofiler.profilebegin("Commit")
end
function profileCommitAfter()
	microprofiler.profileend()
end

return {
	startTimerSampling = startTimerSampling,
	endTimerSampling = endTimerSampling,
	profileRootBeforeUnitOfWork = if ReactMicroprofilerLevel >= 1 then profileRootBeforeUnitOfWork else noop,

	profileRootAfterYielding = if ReactMicroprofilerLevel >= 1 then profileRootAfterYielding else noop,

	enableUnitOfWorkProfiling = ReactMicroprofilerLevel >= 10,
	profileUnitOfWorkBefore = if ReactMicroprofilerLevel >= 10 then profileUnitOfWorkBefore else noop,

	profileUnitOfWorkAfter = if ReactMicroprofilerLevel >= 10 then profileUnitOfWorkAfter else noop,

	profileCommitBefore = if ReactMicroprofilerLevel >= 5 then profileCommitBefore else noop,

	profileCommitAfter = if ReactMicroprofilerLevel >= 5 then profileCommitAfter else noop,
}