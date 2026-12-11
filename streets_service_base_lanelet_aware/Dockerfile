ARG DOCKER_ORG=usdotfhwastoldev
ARG UBUNTU_CODENAME=focal
ARG DOCKER_TAG=develop-focal
FROM ${DOCKER_ORG}/streets_service_base:${DOCKER_TAG}
ENV LANELET2_MAP="/home/carma-streets/MAP/Intersection.osm"
COPY ./build_scripts /opt/carma-streets/build_scripts
RUN /opt/carma-streets/build_scripts/install_lanelet2_dependencies.sh
