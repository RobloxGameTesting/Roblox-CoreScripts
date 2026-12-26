local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)
local ReactIs = require(parent.ReactIs)

local Wrappers = require(Foundation.Utility.Wrappers)
local ContentProvider = Wrappers.Services.ContentProvider

local Types = require(Foundation.Components.Types)

local function isFinalAssetFetchStatus(assetFetchStatus): boolean -- 2 equivalent calls inferred from this helper
	return assetFetchStatus == Enum.AssetFetchStatus.Success
		or assetFetchStatus == Enum.AssetFetchStatus.Failure
		or assetFetchStatus == Enum.AssetFetchStatus.TimedOut
end

local function attachOnLoaded(p: string?, callback)
	if p == nil then
		return
	end

	local assetFetchStatus = ContentProvider:GetAssetFetchStatus(p)
	if isFinalAssetFetchStatus(assetFetchStatus) then -- inferred equivalent call
		callback(assetFetchStatus)
		return
	end

	return ContentProvider:GetAssetFetchStatusChangedSignal(p):Connect(function(assetFetchStatus)
		if isFinalAssetFetchStatus(assetFetchStatus) then -- inferred equivalent call
			callback(assetFetchStatus)
		end
	end)
end

local function useOnLoaded(object, callback)
	React.useEffect(function()
		if not callback then
			return
		end

		local connection
		local function disconnectConnection() -- 4 equivalent calls inferred from this helper
			if connection then
				connection:Disconnect()
				connection = nil
			end
		end

		local function handleFinalStatus(p)
			disconnectConnection() -- inferred equivalent call
			callback(p)
		end

		if ReactIs.isBinding(object) then
			connection = attachOnLoaded(object:getValue(), handleFinalStatus)

			local fn = React.__subscribeToBinding(object, function(p: string)
				disconnectConnection() -- inferred equivalent call
				connection = attachOnLoaded(p, handleFinalStatus)
			end)

			return function()
				fn()
				disconnectConnection() -- inferred equivalent call
			end
		end

		connection = attachOnLoaded(object, handleFinalStatus)

		return function()
			disconnectConnection() -- inferred equivalent call
		end
	end, { object, callback })
end

return useOnLoaded