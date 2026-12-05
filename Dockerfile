ARG CSI_IMAGE=moosefs/moosefs-csi:1.1.0-4.59.2@sha256:1a57480b2579f21695e90cc84b77356150323ca427cae36a45a5f68dd72fe66b
FROM ${CSI_IMAGE} AS csi

FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl gpg && \
    curl -fsSL https://repository.moosefs.com/moosefs.key -o /tmp/moosefs.key && \
    echo '1eec35a43e991e97c777bc175ac87542ef9d5af2a90eb6d6982db61754db64cf  /tmp/moosefs.key' | sha256sum -c - && \
    gpg --dearmor -o /usr/share/keyrings/moosefs.gpg /tmp/moosefs.key && \
    echo 'deb [signed-by=/usr/share/keyrings/moosefs.gpg] https://repository.moosefs.com/moosefs-5/apt/debian/bookworm bookworm main' > /etc/apt/sources.list.d/moosefs.list && \
    apt-get update && \
    apt-get install -y --no-install-recommends moosefs-pro-client=5.1.0-1 fuse3 util-linux && \
    test -x /usr/bin/mfsmount && test -x /usr/bin/mfsgetquota && \
    test -x /usr/bin/mfssetquota && test -x /sbin/mount.moosefs && \
    rm /tmp/moosefs.key
COPY --from=csi /bin/moosefs-csi-plugin /bin/moosefs-csi-plugin
ENTRYPOINT ["/bin/moosefs-csi-plugin"]
