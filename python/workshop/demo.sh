#! env bash
. ../../base.sh

for i in $(docker images -q python-example); do
  docker rmi $i
done

clear
banner "Here's an existing application and its Dockerfile."
pei "$BATCAT not-linky.Dockerfile"

wait
banner "Build and run the image."
pe "docker build -t python-example:notlinky -f not-linky.Dockerfile ."
pe "docker run --rm python-example:notlinky"

wait
banner "Check the image size and vulnerabilities."
pei "docker images python-example"
pe "grype python-example:notlinky"

wait
banner "To be fair, let's use the slim variant of the base image."
pei "$BATCAT not-linky-slim.Dockerfile"
pe "$DIFFTOOL not-linky.Dockerfile not-linky-slim.Dockerfile"
pe "docker build -t python-example:notlinky-slim -f not-linky-slim.Dockerfile ."
pe "docker run --rm python-example:notlinky-slim"

wait
banner "Re-check the image size and vulnerabilities."
pei "docker images python-example"
pe "grype python-example:notlinky-slim"


wait
banner "Now let's migrate it to a Chainguard image."
pei "$BATCAT linky-initial.Dockerfile"
pe "$DIFFTOOL not-linky.Dockerfile linky-initial.Dockerfile"
pe "docker build -t python-example:linky -f linky-initial.Dockerfile ."

banner "Something went wrong. Let's fix it with a multi-stage build."
wait
pei "$BATCAT linky-mstage.Dockerfile"
pe "$DIFFTOOL linky-initial.Dockerfile linky-mstage.Dockerfile"
pe "docker build -t python-example:linky -f linky-mstage.Dockerfile ."
pe "docker run --rm python-example:linky"

banner "That works, but the copy is brittle.  Let's use a venv."
wait
pei "$BATCAT linky-venv.Dockerfile"
pe "$DIFFTOOL linky-mstage.Dockerfile linky-venv.Dockerfile"
pe "docker build -t python-example:linky -f linky-venv.Dockerfile ."
pe "docker run --rm python-example:linky"

wait
banner "It should be significantly smaller and have fewer vulnerabilities than not-linky."
pei "docker images python-example"
pe "grype python-example:linky"

echo "Done.


  You can run the following to clean up the images:
     docker rmi python-example:notlinky python-example:notlinky-slim python-example:linky
"