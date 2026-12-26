local function noop() end

local function createLoggingSink(callback)
	local fn = callback or print
	return {
		recordDownload = function(data)
			fn(
				`[media] download moment={data.momentId} kind={data.assetKind} dt={data.durationSeconds}s ok={data.success}`
			)
		end,
		recordDecode = function(data)
			fn(`[media] decode moment={data.momentId} dt={data.durationSeconds}s ok={data.success}`)
		end,
		recordTimeToFirstFrame = function(p)
			fn(`[media] ttff moment={p.momentId} dt={p.durationSeconds}s`)
		end,
		recordCache = function(data)
			fn(`[media] cache moment={data.momentId} stage={data.stage} kind={data.assetKind} hit={data.hit}`)
		end,
		recordSoftwareFallback = function(p)
			fn(`[media] software-fallback moment={p.momentId}`)
		end,
		recordDwell = function(p)
			fn(`[media] dwell moment={p.momentId} dt={p.durationSeconds}s`)
		end,
	}
end

return {
	noopSink = {
		recordDownload = noop,
		recordDecode = noop,
		recordTimeToFirstFrame = noop,
		recordCache = noop,
		recordSoftwareFallback = noop,
		recordDwell = noop,
	},

	createLoggingSink = createLoggingSink,
}