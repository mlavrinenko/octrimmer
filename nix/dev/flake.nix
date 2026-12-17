# The dev shell's own inputs. The root flake's `dev` partition reads them
# through flake-parts, so they live in this lock and never in the root one,
# which every flake that takes octrimmer as an input copies. Nothing here is
# built from this flake: update an input with
# `nix flake update --flake ./nix/dev <input>`.
{
  inputs = {
    jscpd.url = "github:kucherenko/jscpd/v5.4.3";
    outdatty = {
      url = "github:mlavrinenko/outdatty/fc68216c4a4774cf0322fab5925b91cba74c2f95";
      # Used only by outdatty's own dev shell; cut the qahq dependency.
      inputs.qahq.follows = "";
    };
  };

  outputs = _: { };
}
