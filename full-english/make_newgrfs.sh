# Make grf outputs
# Builds the output grfs (does not process image files from sources)
# If given an argument, copies the grfs to that path once complete
# eg. /my/install/of/openttd/newgrf/

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Use local scripts from scripts directory
SCRIPTS_DIR="$SCRIPT_DIR/scripts"

cd "$SCRIPT_DIR/newgrf"

function buildnewgrf() {
	python3 $SCRIPTS_DIR/nml_preprocessor.py ${1} 32ez
	mv ${1}_32ez.nml ${1}.nml
	nmlc ${1}.nml --quiet -c -l lang/${1}
	cp ../README.md readme.txt
	cp ../CHANGELOG.md changelog.txt
	cp ../../LICENSE license.txt
	tar -cf ${1}.tar ${1}.grf readme.txt license.txt changelog.txt
	rm readme.txt license.txt
}

buildnewgrf full-english_uk-townset

if [ ! -z "$1" ]; then
  cp *.grf "$1"
fi

cd ..
