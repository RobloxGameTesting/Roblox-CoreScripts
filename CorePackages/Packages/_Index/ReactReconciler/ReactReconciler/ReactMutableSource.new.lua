-- 6 of 6 functions are the same as in ReactReconciler 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local Packages = script.Parent.Parent
local ReactGlobals = require(Packages.ReactGlobals)

local console = require(Packages.Shared).console

local exports = {}

local ReactTypes = require(Packages.Shared)

local ReactInternalTypes = require(script.Parent.ReactInternalTypes)

local isPrimaryRenderer = require(script.Parent.ReactFiberHostConfig).isPrimaryRenderer

local workInProgressSources = {}

local rendererSigil
if ReactGlobals.__DEV__ then
	rendererSigil = {}
end

function exports.markSourceAsDirty(workInProgressSource)
	table.insert(workInProgressSources, workInProgressSource)
end

function exports.resetWorkInProgressVersions()
	for _, mutableSource in workInProgressSources do
		if isPrimaryRenderer then
			mutableSource._workInProgressVersionPrimary = nil
		else
			mutableSource._workInProgressVersionSecondary = nil
		end
	end
	table.clear(workInProgressSources)
end

function exports.getWorkInProgressVersion(mutableSource)
	if isPrimaryRenderer then
		return mutableSource._workInProgressVersionPrimary
	end
	return mutableSource._workInProgressVersionSecondary
end

function exports.setWorkInProgressVersion(mutableSource, version_)
	if isPrimaryRenderer then
		mutableSource._workInProgressVersionPrimary = version_
	else
		mutableSource._workInProgressVersionSecondary = version_
	end
	table.insert(workInProgressSources, mutableSource)
end

function exports.warnAboutMultipleRenderersDEV(mutableSource)
	if ReactGlobals.__DEV__ then
		if isPrimaryRenderer then
			if mutableSource._currentPrimaryRenderer == nil then
				mutableSource._currentPrimaryRenderer = rendererSigil
			elseif mutableSource._currentPrimaryRenderer ~= rendererSigil then
				console.error(
					"Detected multiple renderers concurrently rendering the same mutable source. This is currently unsupported."
				)
			end
		elseif mutableSource._currentSecondaryRenderer == nil then
			mutableSource._currentSecondaryRenderer = rendererSigil
		elseif mutableSource._currentSecondaryRenderer ~= rendererSigil then
			console.error(
				"Detected multiple renderers concurrently rendering the same mutable source. This is currently unsupported."
			)
		end
	end
end

function exports.registerMutableSourceForHydration(root, mutableSource)
	local getVersion = mutableSource._getVersion
	local version_ = getVersion(mutableSource._source)

	if root.mutableSourceEagerHydrationData == nil then
		root.mutableSourceEagerHydrationData = { mutableSource, version_ }
	end
end

return exports