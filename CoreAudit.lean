import GaussianModel.RationalPoints.Main
import GaussianModel.Foundations.RiemannHypothesisAndCodes
import GaussianModel.Foundations.CategoriesAndStructures.Main
import GaussianModel.Arakelov.Spectrum.Points.HardSubspaces.Main
import Results.AllFields.Covers.ExistenceOfData

-- The statement must be Mathlib's own RH, not a local copy
#print RiemannHypothesis
#check (GaussianFoundations.Main.riemann : _root_.RiemannHypothesis)

theorem audit_categoriesGiveWeil : GaussianFoundations.Statement.CategoriesGiveWeil :=
  GaussianFoundations.Bridge.categoriesGiveWeil

#print axioms GaussianFoundations.Main.riemann
#print axioms GaussianFoundations.Points.main
#print axioms GaussianFoundations.Points.scalarsExist
#print axioms GaussianFoundations.Points.hardExampleExists
#print axioms audit_categoriesGiveWeil
#print axioms MainClauses.ArithmeticGeometry.Zeros.presentationsExist_holds
