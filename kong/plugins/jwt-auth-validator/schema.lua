local typedefs = require "kong.db.schema.typedefs"

return {
  name = "jwt-auth-validator",
  fields = {
    { consumer = typedefs.no_consumer },
    { protocols = typedefs.protocols_http },
    { config = {
        type = "record",
        fields = {
          { whitelist_paths = { type = "array", elements = { type = "string" }, default = {} } },
        },
      },
    },
  },
}