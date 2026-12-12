class A {
  f(x:Int,y:Int):Int { x-y };
  fresh():SELF_TYPE { new SELF_TYPE };
};
class B inherits A {
  f(x:Int,y:Int):Int { x+y };
};
class Main inherits IO {
  fact(n:Int):Int { if n <= 1 then 1 else n * fact(n-1) fi };
  main():Object {
    let a:A <- (new B).fresh() in {
      out_int(a.f(8,3)).out_string(" ");
      out_int(a@A.f(8,3)).out_string(" ");
      case a of
        x:A => out_int(0);
        y:B => out_int(fact(5));
      esac;
      out_string("\n");
    }
  };
};
