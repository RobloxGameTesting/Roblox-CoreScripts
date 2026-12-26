local Version = require(script.Parent.Version)

local DsnUtils = {}

function DsnUtils.parse_dsn(text: string)
	if not text or text == "" then
		return nil, "DSN is required"
	end

	local protocol, match, match2 = text:match("^(https?)://([^@]+)@(.+)$")

	if not protocol or not match or not match2 then
		return nil, "Invalid DSN format"
	end

	local public_key, secret_key = match:match("^([^:]+):(.+)$")
	if not public_key then
		public_key = match
		secret_key = ""
	end

	if not public_key or public_key == "" then
		return nil, "Invalid DSN format"
	end

	local host, path = match2:match("^([^/]+)(.*)$")
	if not host or not path or path == "" then
		return nil, "Invalid DSN format"
	end

	local project_id = path:match("/([%d]+)$")
	if not project_id then
		return nil, "Could not extract project ID from DSN"
	end

	return {
		protocol = protocol,
		public_key = public_key,
		secret_key = secret_key or "",
		host = host,
		path = path,
		project_id = project_id,
	}, nil
end

function DsnUtils.build_ingest_url(p): string
	return `https://{p.host}/api/{p.project_id}/store/`
end

function DsnUtils.build_envelope_url(p): string
	return `https://{p.host}/api/{p.project_id}/envelope/`
end

function DsnUtils.build_auth_header(p): string
	return `Sentry sentry_version={Version.SENTRY_VERSION}, sentry_key={p.public_key}, sentry_client=sentry-lua/{Version.SDK_VERSION}`
end

return DsnUtils