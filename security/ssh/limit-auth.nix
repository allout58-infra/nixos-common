{...}: {
  config = {
    services.openssh = {
      settings = {
        PermitRootLogin = "no";
        KbdInteractiveAuthentication = false;
        PasswordAuthentication = false;
        PubkeyAuthentication = true;
        AuthenticationMethods = "publickey";
        PermitEmptyPasswords = false;
        HostbasedAuthentication = false;
      };
    };
  };
}
