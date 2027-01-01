#----------------------------------------------------------------------
#           GLOBAL MAKEFILE
#----------------------------------------------------------------------

# Local settings (optional). See Makefile.local.example for an example.
# WARNING: do not commit to a repository!
-include Makefile.local

# Eliom settings. Contains all variables.
include Makefile.options

# Database rules.
include Makefile.db

# Places and addresses of the map
include Makefile.import

# Engine and data of the map
include Makefile.map

# Styles (CSS, SASS...).
include Makefile.style

# Ocsigen-start makefile
# Makefile.PROJECT_NAME is also included in this makefile
include Makefile.os

# Mobile app makefile
include Makefile.mobile
