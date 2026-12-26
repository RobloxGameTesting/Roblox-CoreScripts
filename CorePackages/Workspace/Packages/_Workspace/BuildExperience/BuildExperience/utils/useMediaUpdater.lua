local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local Promise = require(parent.Promise)

local AssetUserAuth = require(parent.DataHydration.AssetUserAuth)
local getAssetUserAuthStore = AssetUserAuth.getAssetUserAuthStore

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local Debug = CreatorAgentChat.debug

local formatError = require(script.Parent.formatError)

local function useMediaUpdater(p)
	local ref = React.useRef(Promise.resolve())
	local onSuccess = p and p.onSuccess
	local onError = p and p.onError

	local callback = React.useCallback(function(callback, p: string)
		Debug.log("info", `media_updater {p} enqueued`)
		local promise = ref.current:catch(function()
			return nil
		end)
			:andThen(callback)
			:andThen(function(p)
				return getAssetUserAuthStore().pollUntilDone(p)
			end)
			:andThen(function(p)
				if typeof(p) == "table" and p.status == "timed_out" then
					return Promise.reject("Operation did not complete in time")
				end
				return if p.status == "done" then p.operation else p
			end)

		ref.current = promise:catch(function()
			return nil
		end)

		return promise:andThen(function(p2)
			Debug.log("info", `media_updater {p} succeeded`)
			if onSuccess then
				onSuccess()
			end
			return p2
		end)
			:catch(function(err)
				local err2 = formatError(err)
				Debug.log("warn", `media_updater {p} failed`, { error = err2 })
				if onError then
					onError(err2)
				end
				return Promise.reject(err)
			end)
	end, { onSuccess, onError })

	local setIcon = React.useCallback(function(p: string, p2)
		return callback(function()
			return Promise.resolve(p2):andThen(function(p3: string)
				return getAssetUserAuthStore().updateIcon(p, p3)
			end)
		end, "setIcon")
	end, { callback })

	local addPreview = React.useCallback(
		function(p: string, p2)
			return callback(function()
				local assetUserAuthStore = getAssetUserAuthStore()
				return Promise.resolve(p2):andThen(function(p3: string)
					return assetUserAuthStore.getPreviews(p):andThen(function(p4)
						local clone = table.clone(p4)
						table.insert(clone, { asset = `assets/{p3}` })
						return assetUserAuthStore.updatePreviews(p, clone)
					end)
				end)
			end, "addPreview")
		end,
		{ callback }
	)

	local replacePreview = React.useCallback(
		function(p: string, p2, asset: string)
			return callback(function()
				local assetUserAuthStore = getAssetUserAuthStore()
				return Promise.resolve(p2):andThen(function(p3: string)
					return assetUserAuthStore.getPreviews(p):andThen(function(items)
						local foundKey
						for k, item in items do
							if item.asset == asset then
								foundKey = k
								break
							end
						end
						if foundKey == nil then
							return Promise.reject(`Preview "{asset}" not found`)
						end
						local clone = table.clone(items)
						local clone2 = table.clone(items[foundKey])
						clone2.asset = `assets/{p3}`
						clone[foundKey] = clone2
						return assetUserAuthStore.updatePreviews(p, clone)
					end)
				end)
			end, "replacePreview")
		end,
		{ callback }
	)

	local removePreview = React.useCallback(function(p: string, asset: string)
		return callback(function()
			local assetUserAuthStore = getAssetUserAuthStore()
			return assetUserAuthStore.getPreviews(p):andThen(function(items)
				local index
				for k, item in items do
					if item.asset == asset then
						index = k
						break
					end
				end
				if index == nil then
					return Promise.reject(`Preview "{asset}" not found`)
				end
				local clone = table.clone(items)
				table.remove(clone, index)
				return assetUserAuthStore.updatePreviews(p, clone)
			end)
		end, "removePreview")
	end, { callback })

	return {
		setIcon = setIcon,
		addPreview = addPreview,
		replacePreview = replacePreview,
		removePreview = removePreview,
	}
end

return useMediaUpdater