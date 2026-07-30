FROM rosettacommons/rosetta:mpi-420

# Author label
LABEL maintainer="Delilah Maloney <Delilah.Maloney@tufts.edu>"

# Help message
LABEL description="This container contains GADGET-4 installed based with rosetta image"

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    git \
    libgsl-dev \
    libfftw3-dev \
    libfftw3-mpi-dev \
    libhdf5-mpi-dev \
    libgmp-dev \
    libhwloc-dev \
    pkg-config \
    && rm -rf /var/lib/apt/lists/*

# Fail fast if the base image doesn't actually expose an MPI compiler wrapper.
RUN command -v mpicc && command -v mpirun

ENV GADGET4_DIR=/opt/gadget4
WORKDIR ${GADGET4_DIR}

RUN git clone https://gitlab.mpcdf.mpg.de/vrs/gadget4.git . \
    && git submodule update --init --recursive

# Start from the bundled example config; override by mounting/copying your own
# Config.sh and Makefile.systype before building for a real simulation setup.
RUN cp Template-config/Config.sh Config.sh \
    && cp Template-config/Makefile.systype Makefile.systype

RUN make -j"$(nproc)"

ENV PATH="${GADGET4_DIR}:${PATH}"

ENTRYPOINT ["mpirun", "--allow-run-as-root", "/opt/gadget4/Gadget4"]
CMD ["--help"]
