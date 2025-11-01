# Dockerfile
FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
RUN apt update && \
    apt install -y wget gpg apt-transport-https software-properties-common \
                   locales libx11-xcb1 libasound2 libxss1 libnss3 libxshmfence1 \
                   libgbm1 libxkbfile1 xdg-utils libsecret-1-0 libnotify4 \
                   libglib2.0-bin openssh-server sudo openssl vim git openssh-client ca-certificates bash-completion && \
    locale-gen en_US.UTF-8 zh_CN.UTF-8 && \
    mkdir /var/run/sshd
    # update-locale LANG=zh_CN.UTF-8

# 安装 VS Code
RUN wget -qO- https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor > /usr/share/keyrings/packages.microsoft.gpg && \
    echo "deb [arch=amd64 signed-by=/usr/share/keyrings/packages.microsoft.gpg] https://packages.microsoft.com/repos/code stable main" \
        > /etc/apt/sources.list.d/vscode.list && \
    apt update && apt install -y code && \
    apt clean && rm -rf /var/lib/apt/lists/*


# 创建一个和宿主机用户一致的用户
ARG USER_ID
ARG GROUP_ID
RUN groupadd -g ${GROUP_ID} devuser && \
    useradd -m -u ${USER_ID} -g ${GROUP_ID} devuser && \
    echo "devuser:devuser" | chpasswd && adduser devuser sudo && \
    chsh -s /bin/bash devuser

# Enable sshd access from outside
RUN ssh-keygen -A && \
    sed -i 's/#Port 22/Port 22/' /etc/ssh/sshd_config && \
    sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config && \
    sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config 


# 配置 GitHub SSH 使用 443 端口
USER devuser
RUN mkdir -p /home/devuser/.ssh && \
    echo "Host github.com\n\
    Hostname ssh.github.com\n\
    Port 443\n\
    User git\n" > /home/devuser/.ssh/config && \
    chmod 600 /home/devuser/.ssh/config

# 可选：为 Git 设置用户名邮箱（自行修改）
RUN git config --global user.name "Ge Liangchen" && \
    git config --global user.email "katsu119@foxmail.com"


# 默认用户与工作目录
# WORKDIR /mnt/home
# ENV LANG=zh_CN.UTF-8

EXPOSE 22
USER root
CMD ["/usr/sbin/sshd", "-D"]
