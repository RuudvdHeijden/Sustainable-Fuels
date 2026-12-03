function Sp = loadSpecies(dbFile, names)
% Loads the NASA polynomial data of the species in names (cell array of names),
% in the same order, from the NASA thermal database (.mat file).
db = load(dbFile, 'Sp');
Sp = db.Sp([]);
for i = 1:length(names)
    idx = find(strcmp({db.Sp.Name}, names{i}), 1);
    if isempty(idx)
        error('loadSpecies: species %s not found in %s', names{i}, dbFile);
    end
    Sp(i) = db.Sp(idx);
end
end
