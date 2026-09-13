{...}: {
  age.secrets = {
    "cloudflare-dns-challenge".file = ./cloudflare-dns-challenge.age;
    "jhollowell-email".file = ./my-email.age;
    "booklore-db".file = ./booklore-db.age;
    "restic-repo-password".file = ./restic-repo-password.age;
  };
}
